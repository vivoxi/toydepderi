import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

/// Minimal storage interface — keeps PinRepository testable without platform plugins.
abstract class AbstractSecureStorage {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String? value});
  Future<void> delete({required String key});
}

class PinRepository {
  final AbstractSecureStorage storage;
  final DateTime Function() _now;

  static const _kPinDataKey = 'pin_data';
  static const _kFailCountKey = 'pin_fail_count';
  static const _kLockedUntilKey = 'pin_locked_until';
  static const _kLockThreshold = 5;
  static const lockDuration = Duration(seconds: 30);

  PinRepository({required this.storage, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  String _hash(String salt, String pin) {
    final input = utf8.encode('$salt$pin');
    return sha256.convert(input).toString();
  }

  Future<void> setPin(String pin) async {
    final salt = const Uuid().v4();
    final hash = _hash(salt, pin);
    final data = jsonEncode({'salt': salt, 'hash': hash});
    await storage.write(key: _kPinDataKey, value: data);
    await _resetFailures();
  }

  /// Returns true if PIN matches. Tracks fail count; resets on success.
  Future<bool> verifyPin(String pin) async {
    final raw = await storage.read(key: _kPinDataKey);
    if (raw == null) return false;

    final data = jsonDecode(raw) as Map<String, dynamic>;
    final salt = data['salt'] as String;
    final storedHash = data['hash'] as String;
    final match = _hash(salt, pin) == storedHash;

    if (match) {
      await _resetFailures();
    } else {
      final countRaw = await storage.read(key: _kFailCountKey);
      final count = (int.tryParse(countRaw ?? '0') ?? 0) + 1;
      await storage.write(key: _kFailCountKey, value: '$count');
      if (count >= _kLockThreshold) {
        final until = _now().add(lockDuration).millisecondsSinceEpoch;
        await storage.write(key: _kLockedUntilKey, value: '$until');
      }
    }

    return match;
  }

  /// Returns true while the lockout window is active. Once the window elapses
  /// the failure counter is cleared so the user can retry — this is what makes
  /// the lockout temporary instead of permanent.
  Future<bool> isLocked() async {
    final countRaw = await storage.read(key: _kFailCountKey);
    final count = int.tryParse(countRaw ?? '0') ?? 0;
    if (count < _kLockThreshold) return false;

    final untilRaw = await storage.read(key: _kLockedUntilKey);
    final untilMs = int.tryParse(untilRaw ?? '');
    if (untilMs == null) return false;

    if (_now().millisecondsSinceEpoch >= untilMs) {
      await _resetFailures();
      return false;
    }
    return true;
  }

  /// Remaining lockout time, or [Duration.zero] when not locked.
  Future<Duration> lockRemaining() async {
    final untilRaw = await storage.read(key: _kLockedUntilKey);
    final untilMs = int.tryParse(untilRaw ?? '');
    if (untilMs == null) return Duration.zero;
    final remaining = untilMs - _now().millisecondsSinceEpoch;
    return remaining > 0 ? Duration(milliseconds: remaining) : Duration.zero;
  }

  Future<bool> hasPin() async {
    return await storage.read(key: _kPinDataKey) != null;
  }

  Future<void> clearPin() async {
    await storage.delete(key: _kPinDataKey);
    await _resetFailures();
  }

  Future<void> _resetFailures() async {
    await storage.write(key: _kFailCountKey, value: '0');
    await storage.delete(key: _kLockedUntilKey);
  }
}

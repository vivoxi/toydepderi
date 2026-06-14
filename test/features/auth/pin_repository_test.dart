import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart';
import 'package:toy_depderi/features/auth/presentation/pin_provider.dart';

/// In-memory fake for AbstractSecureStorage — no platform plugins needed in tests.
class FakeSecureStorage implements AbstractSecureStorage {
  final Map<String, String> _store = {};

  @override
  Future<String?> read({required String key}) async => _store[key];

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }

  @override
  Future<void> delete({required String key}) async => _store.remove(key);
}

void main() {
  late PinRepository repo;

  setUp(() => repo = PinRepository(storage: FakeSecureStorage()));

  test('isLocked: clears after the lockout window elapses', () async {
    var now = DateTime(2026, 1, 1, 12, 0, 0);
    final timed = PinRepository(storage: FakeSecureStorage(), now: () => now);
    await timed.setPin('123456');
    for (int i = 0; i < 5; i++) {
      await timed.verifyPin('000000');
    }
    expect(await timed.isLocked(), isTrue);

    // Advance past the 30s lockout window.
    now = now.add(const Duration(seconds: 31));
    expect(await timed.isLocked(), isFalse,
        reason: 'lock must auto-clear so the user can retry');

    // After the window, the correct PIN must unlock (count was reset).
    expect(await timed.verifyPin('123456'), isTrue);
  });

  test('setPin + verifyPin round-trip: correct PIN returns true', () async {
    await repo.setPin('123456');
    expect(await repo.verifyPin('123456'), isTrue);
  });

  test('verifyPin: wrong PIN returns false', () async {
    await repo.setPin('123456');
    expect(await repo.verifyPin('999999'), isFalse);
  });

  test('verifyPin: no PIN set returns false', () async {
    expect(await repo.verifyPin('123456'), isFalse);
  });

  test('isLocked: false after 4 failed attempts', () async {
    await repo.setPin('123456');
    for (int i = 0; i < 4; i++) {
      await repo.verifyPin('000000');
    }
    expect(await repo.isLocked(), isFalse);
  });

  test('isLocked: true after 5 failed attempts', () async {
    await repo.setPin('123456');
    for (int i = 0; i < 5; i++) {
      await repo.verifyPin('000000');
    }
    expect(await repo.isLocked(), isTrue);
  });

  test('PinNotifier: enabled without stored PIN stays authenticated', () async {
    final notifier = PinNotifier(repo: repo, pinEnabled: true);
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state, isTrue);
  });

  test('PinNotifier: enabled with stored PIN starts locked', () async {
    await repo.setPin('123456');
    final notifier = PinNotifier(repo: repo, pinEnabled: true);
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state, isFalse);
  });
}

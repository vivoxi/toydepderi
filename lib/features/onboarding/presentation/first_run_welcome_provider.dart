import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _kFirstRunWelcomeSeenKey = 'first_run_welcome_seen';

/// One-time flag for the first-run welcome popup.
///
/// `null`  = still loading from storage (popup hidden — avoids a flash)
/// `false` = not yet seen (show popup once)
/// `true`  = already seen
final firstRunWelcomeProvider =
    StateNotifierProvider<FirstRunWelcomeNotifier, bool?>((ref) {
  return FirstRunWelcomeNotifier();
});

class FirstRunWelcomeNotifier extends StateNotifier<bool?> {
  final _storage = const FlutterSecureStorage();

  FirstRunWelcomeNotifier() : super(null) {
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await _storage.read(key: _kFirstRunWelcomeSeenKey);
      state = value == 'true';
    } catch (_) {
      // Storage unavailable — leave as null so the popup never spuriously
      // appears. It is non-critical UI.
    }
  }

  Future<void> markSeen() async {
    state = true;
    try {
      await _storage.write(key: _kFirstRunWelcomeSeenKey, value: 'true');
    } catch (_) {
      // Best-effort; in-memory flag already prevents re-showing this session.
    }
  }
}

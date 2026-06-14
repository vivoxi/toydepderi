import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _kOnboardingSeenKey = 'onboarding_seen';

final onboardingSeenProvider =
    StateNotifierProvider<OnboardingNotifier, bool>((ref) {
  return OnboardingNotifier();
});

class OnboardingNotifier extends StateNotifier<bool> {
  final _storage = const FlutterSecureStorage();

  OnboardingNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final value = await _storage.read(key: _kOnboardingSeenKey);
    state = value == 'true';
  }

  Future<void> markSeen() async {
    await _storage.write(key: _kOnboardingSeenKey, value: 'true');
    state = true;
  }
}

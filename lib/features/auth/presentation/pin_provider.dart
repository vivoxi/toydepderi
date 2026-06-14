import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class PinNotifier extends StateNotifier<bool> {
  final PinRepository _repo;

  PinNotifier({required PinRepository repo, required bool pinEnabled})
      : _repo = repo,
        super(!pinEnabled) {
    _refreshForSettings(pinEnabled);
  }

  /// Verifies the entered PIN. Returns true on success (also flips state to authenticated).
  Future<bool> verify(String pin) async {
    final ok = await _repo.verifyPin(pin);
    if (ok) state = true;
    return ok;
  }

  Future<bool> isLocked() => _repo.isLocked();

  void authenticate() => state = true;

  void lock() => state = false;

  Future<void> setPinEnabled(bool enabled) => _refreshForSettings(enabled);

  Future<void> _refreshForSettings(bool enabled) async {
    if (!enabled) {
      state = true;
      return;
    }

    final hasPin = await _repo.hasPin();
    state = !hasPin;
  }
}

final pinProvider = StateNotifierProvider<PinNotifier, bool>((ref) {
  final pinEnabled = ref.watch(settingsProvider).pinEnabled;
  final repo = ref.watch(pinRepositoryProvider);
  final notifier = PinNotifier(repo: repo, pinEnabled: pinEnabled);
  ref.listen(settingsProvider.select((settings) => settings.pinEnabled),
      (_, enabled) {
    notifier.setPinEnabled(enabled);
  });
  return notifier;
});

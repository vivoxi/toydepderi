import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';

class SettingsNotifier extends StateNotifier<AppSettingsModel> {
  final SettingsRepository _dao;

  SettingsNotifier(this._dao) : super(const AppSettingsModel()) {
    _load();
  }

  Future<void> _load() async {
    try {
      state = await _dao.getSettings();
    } catch (e, stack) {
      // Settings load failed — keep defaults, log for diagnostics
      debugPrint('SettingsNotifier: failed to load settings: $e\n$stack');
    }
  }

  Future<void> setLanguage(String code) async {
    state = state.copyWith(language: code);
    await _dao.saveSettings(state);
  }

  Future<void> setDisplayCurrency(String currency) async {
    state = state.copyWith(displayCurrency: currency);
    await _dao.saveSettings(state);
  }

  Future<void> setPinEnabled(bool enabled) async {
    state = state.copyWith(pinEnabled: enabled);
    await _dao.saveSettings(state);
  }

  Future<void> setUserName(String? name) async {
    final trimmed = name?.trim();
    state = state.copyWith(
      userName: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
    await _dao.saveSettings(state);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsModel>((ref) {
  return SettingsNotifier(ref.watch(settingsDaoProvider));
});

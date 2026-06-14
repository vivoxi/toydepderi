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

  Future<void> setDefaultCurrency(String currency) async {
    state = state.copyWith(defaultCurrency: currency);
    await _dao.saveSettings(state);
  }

  Future<void> setDefaultRate(double rate) async {
    state = state.copyWith(defaultRate: rate);
    await _dao.saveSettings(state);
  }

  Future<void> setPinEnabled(bool enabled) async {
    state = state.copyWith(pinEnabled: enabled);
    await _dao.saveSettings(state);
  }

  Future<void> setAutoApplyCredit(bool value) async {
    state = state.copyWith(autoApplyCreditBalance: value);
    await _dao.saveSettings(state);
  }

  Future<void> setCloudEnabled(bool enabled) async {
    state = state.copyWith(cloudEnabled: enabled);
    await _dao.saveSettings(state);
  }

  Future<void> setUserName(String? name) async {
    final trimmed = name?.trim();
    state = state.copyWith(
      userName: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
    await _dao.saveSettings(state);
  }

  Future<void> setExpensesEnabled(bool enabled) async {
    state = state.copyWith(expensesEnabled: enabled);
    await _dao.saveSettings(state);
  }

  Future<void> setKassaEnabled(bool enabled) async {
    state = state.copyWith(kassaEnabled: enabled);
    await _dao.saveSettings(state);
  }

  Future<void> setOpeningCashTmt(int cents) async {
    state = state.copyWith(openingCashTmt: cents);
    await _dao.saveSettings(state);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettingsModel>((ref) {
  return SettingsNotifier(ref.watch(settingsDaoProvider));
});

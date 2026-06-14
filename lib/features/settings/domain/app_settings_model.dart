import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings_model.freezed.dart';

@freezed
class AppSettingsModel with _$AppSettingsModel {
  const factory AppSettingsModel({
    @Default('TMT') String displayCurrency,
    @Default('TMT') String defaultCurrency,
    @Default(20.0) double defaultRate,
    @Default(false) bool pinEnabled,
    @Default(false) bool autoApplyCreditBalance,
    @Default('tk') String language,
    @Default(false) bool cloudEnabled,
    String? userName,
    @Default(true) bool expensesEnabled,
    @Default(true) bool kassaEnabled,
    @Default(0) int openingCashTmt,
  }) = _AppSettingsModel;

  const AppSettingsModel._();

  Locale get locale => Locale(language);
}

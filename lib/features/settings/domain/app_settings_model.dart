import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings_model.freezed.dart';

@freezed
class AppSettingsModel with _$AppSettingsModel {
  const factory AppSettingsModel({
    @Default('TMT') String displayCurrency,
    @Default(false) bool pinEnabled,
    @Default('tk') String language,
    String? userName,
  }) = _AppSettingsModel;

  const AppSettingsModel._();

  Locale get locale => Locale(language);
}

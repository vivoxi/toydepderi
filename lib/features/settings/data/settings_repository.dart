import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';

abstract class SettingsRepository {
  Future<AppSettingsModel> getSettings();
  Stream<AppSettingsModel> watchSettings();
  Future<void> saveSettings(AppSettingsModel settings);
}

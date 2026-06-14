import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [AppSettings])
class SettingsDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoImplMixin
    implements SettingsRepository {
  SettingsDaoImpl(super.db);

  @override
  Future<AppSettingsModel> getSettings() async {
    final row = await (select(appSettings)
          ..where((s) => s.id.equals(1)))
        .getSingleOrNull();
    return row == null ? const AppSettingsModel() : _rowToSettings(row);
  }

  @override
  Stream<AppSettingsModel> watchSettings() {
    return (select(appSettings)..where((s) => s.id.equals(1)))
        .watchSingleOrNull()
        .map((row) => row == null ? const AppSettingsModel() : _rowToSettings(row));
  }

  @override
  Future<void> saveSettings(AppSettingsModel settings) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion(
        id: const Value(1),
        displayCurrency: Value(settings.displayCurrency),
        defaultCurrency: Value(settings.defaultCurrency),
        defaultRate: Value(settings.defaultRate),
        pinEnabled: Value(settings.pinEnabled),
        autoApplyCreditBalance: Value(settings.autoApplyCreditBalance),
        userName: Value(settings.userName),
        language: Value(settings.language),
        cloudEnabled: Value(settings.cloudEnabled),
        expensesEnabled: Value(settings.expensesEnabled),
        kassaEnabled: Value(settings.kassaEnabled),
        openingCashTmt: Value(settings.openingCashTmt),
      ),
    );
  }

  // ── Mapping helpers ────────────────────────────────────────────────────────

  AppSettingsModel _rowToSettings(AppSettingsRow row) {
    return AppSettingsModel(
      displayCurrency: row.displayCurrency,
      defaultCurrency: row.defaultCurrency,
      defaultRate: row.defaultRate,
      pinEnabled: row.pinEnabled,
      autoApplyCreditBalance: row.autoApplyCreditBalance,
      language: row.language,
      userName: row.userName,
      cloudEnabled: row.cloudEnabled,
      expensesEnabled: row.expensesEnabled,
      kassaEnabled: row.kassaEnabled,
      openingCashTmt: row.openingCashTmt,
    );
  }
}

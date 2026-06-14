import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/settings/data/settings_dao.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  tearDown(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  test('saveSettings/getSettings round-trips userName', () async {
    final db = _memoryDb();
    addTearDown(db.close);
    final dao = SettingsDaoImpl(db);

    await dao.saveSettings(const AppSettingsModel(userName: 'Aman'));
    final loaded = await dao.getSettings();

    expect(loaded.userName, 'Aman');
  });

  test('userName defaults to null and persists null', () async {
    final db = _memoryDb();
    addTearDown(db.close);
    final dao = SettingsDaoImpl(db);

    expect(const AppSettingsModel().userName, isNull);

    await dao.saveSettings(const AppSettingsModel(displayCurrency: 'USD'));
    final loaded = await dao.getSettings();
    expect(loaded.userName, isNull);
    expect(loaded.displayCurrency, 'USD');
  });
}

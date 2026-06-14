import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/backup_service.dart';
import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/core/services/license_service_mock.dart';
import 'package:toy_depderi/core/services/trial_service.dart';
import 'package:toy_depderi/core/services/trial_service_mock.dart';
import 'package:toy_depderi/features/auth/data/flutter_secure_storage_adapter.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart';
import 'package:toy_depderi/features/license/data/license_dao.dart';
import 'package:toy_depderi/features/license/data/license_repository.dart';
import 'package:toy_depderi/features/settings/data/settings_dao.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';

// Singleton database instance
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// ── Runtime configuration ──────────────────────────────────────────────────

/// Exposes [RuntimeConfig] to the widget layer. Must be overridden in main()
/// with the loaded config value. Defaults to UnimplementedError if not overridden.
final runtimeConfigProvider = Provider<RuntimeConfig>(
  (ref) => throw UnimplementedError(
      'runtimeConfigProvider must be overridden in main'),
);

// ── DAO / repository providers ──────────────────────────────────────────────

final settingsDaoProvider = Provider<SettingsRepository>((ref) {
  return SettingsDaoImpl(ref.watch(appDatabaseProvider));
});

final pinRepositoryProvider = Provider<PinRepository>((ref) {
  return PinRepository(
    storage: const FlutterSecureStorageAdapter(FlutterSecureStorage()),
  );
});

final licenseDaoProvider = Provider<LicenseRepository>((ref) {
  return LicenseDaoImpl(ref.watch(appDatabaseProvider));
});

// ── Services ────────────────────────────────────────────────────────────────

// Toý is offline / no-server: licensing and trial run on the local mock
// implementations (offline-JWT entitlement tuning is a later task).
final licenseServiceProvider = Provider<LicenseService>((ref) {
  return LicenseServiceMock();
});

final trialServiceProvider = Provider<TrialService>((ref) {
  return TrialServiceMock();
});

/// Shared [BackupService] instance.
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(appDatabaseProvider));
});

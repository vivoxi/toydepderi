import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/backup_service.dart';
import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/core/services/license_service_mock.dart';
import 'package:toy_depderi/core/services/trial_service.dart';
import 'package:toy_depderi/core/services/trial_service_mock.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/core/services/voice_parse_service_mock.dart';
import 'package:toy_depderi/core/services/voice_recorder_service.dart';
import 'package:toy_depderi/features/auth/data/flutter_secure_storage_adapter.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart';
import 'package:toy_depderi/features/contacts/data/contacts_dao.dart';
import 'package:toy_depderi/features/contacts/data/contacts_repository.dart';
import 'package:toy_depderi/features/entries/data/entries_dao.dart';
import 'package:toy_depderi/features/entries/data/entries_repository.dart';
import 'package:toy_depderi/features/license/data/license_dao.dart';
import 'package:toy_depderi/features/license/data/license_repository.dart';
import 'package:toy_depderi/features/payments/data/payments_dao.dart';
import 'package:toy_depderi/features/payments/data/payments_repository.dart';
import 'package:toy_depderi/features/payments/data/credit_balances_dao.dart';
import 'package:toy_depderi/features/payments/data/credit_balances_repository.dart';
import 'package:toy_depderi/features/settings/data/settings_dao.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/expenses/data/expenses_dao.dart';
import 'package:toy_depderi/features/expenses/data/expenses_repository.dart';
import 'package:toy_depderi/features/expenses/data/categories_repository.dart';
import 'package:toy_depderi/features/inbox/data/quick_capture_dao.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';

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

// DAO providers — each creates a DAO from the shared database
final contactsDaoProvider = Provider<ContactsRepository>((ref) {
  return ContactsDaoImpl(ref.watch(appDatabaseProvider));
});

final entriesDaoProvider = Provider<EntriesRepository>((ref) {
  return EntriesDaoImpl(ref.watch(appDatabaseProvider));
});

final paymentsDaoProvider = Provider<PaymentsRepository>((ref) {
  return PaymentsDaoImpl(ref.watch(appDatabaseProvider));
});

final creditBalancesDaoProvider = Provider<CreditBalancesRepository>((ref) {
  return CreditBalancesDaoImpl(ref.watch(appDatabaseProvider));
});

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

final expensesDaoProvider = Provider<ExpensesRepository>((ref) {
  return ExpensesDaoImpl(ref.watch(appDatabaseProvider));
});

final expenseCategoriesDaoProvider = Provider<CategoriesRepository>((ref) {
  return ExpenseCategoriesDaoImpl(ref.watch(appDatabaseProvider));
});

final quickCaptureDaoProvider = Provider<QuickCaptureDao>((ref) {
  return QuickCaptureDao(ref.watch(appDatabaseProvider));
});

final recordAttachmentServiceProvider =
    Provider<RecordAttachmentService>((ref) {
  return RecordAttachmentService(ref.watch(appDatabaseProvider));
});

final connectivityCheckerProvider = Provider<ConnectivityChecker>((ref) {
  return ConnectivityCheckerImpl();
});

// Toý is offline / no-server: licensing and trial run on the local mock
// implementations (offline-JWT entitlement tuning is a later task). The cloud
// (Supabase) license/trial backends were stripped from the hasap fork.
final licenseServiceProvider = Provider<LicenseService>((ref) {
  return LicenseServiceMock();
});

final trialServiceProvider = Provider<TrialService>((ref) {
  return TrialServiceMock();
});

/// Shared [BackupService] instance — replaces the inline constructor that was
/// previously in reports_screen.dart.
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(appDatabaseProvider));
});

/// Parses audio recordings into [ParsedVoiceEntry] objects.
///
/// Voice/AI parsing required a cloud (Gemini) backend, which is out of scope for
/// Toý. The mock keeps the dormant voice UI compiling until that path is removed
/// in the domain rebuild.
final voiceParseServiceProvider = Provider<VoiceParseService>((ref) {
  return VoiceParseServiceMock();
});

/// Records audio from the device microphone.
///
/// Injectable dependencies default to production implementations.
final voiceRecorderServiceProvider = Provider<VoiceRecorderService>((ref) {
  return VoiceRecorderService();
});

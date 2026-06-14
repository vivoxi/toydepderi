import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

class BackupVersionException implements Exception {
  final String message;
  const BackupVersionException(this.message);
  @override
  String toString() => 'BackupVersionException: $message';
}

class BackupParseException implements Exception {
  final String message;
  const BackupParseException(this.message);
  @override
  String toString() => 'BackupParseException: $message';
}

/// A non-destructive summary of a backup file, shown before the irreversible
/// [BackupService.importJson] replaces all local data. Produced by
/// [BackupService.previewFromJson], which runs the same validation as the real
/// import so the preview can never disagree with what the import will accept.
class BackupPreview {
  final int schemaVersion;
  final String? appVersion;
  final DateTime? exportedAt;
  final int people;
  final int events;
  final int guests;
  final int gifts;
  final int expenses;
  final int loans;

  const BackupPreview({
    required this.schemaVersion,
    required this.appVersion,
    required this.exportedAt,
    required this.people,
    required this.events,
    required this.guests,
    required this.gifts,
    required this.expenses,
    required this.loans,
  });
}

/// Plain (unencrypted) JSON backup of the Toý ledger. No binary attachments in
/// v1, so the backup is a single `.json` envelope: a `data` block of all tables
/// plus a sha256 checksum and schema version. The user owns the file (shares it
/// to their own IMO saved messages / storage); it never touches our servers.
class BackupService {
  final AppDatabase _db;
  final String? _appVersion;
  final Future<String> Function() _loadAppVersion;
  final Future<Directory> Function() _loadTemporaryDirectory;

  static const kBackupSchemaVersion = 2;

  BackupService(
    this._db, {
    String? appVersion,
    Future<String> Function()? appVersionLoader,
    Future<Directory> Function()? temporaryDirectoryLoader,
  })  : _appVersion = appVersion,
        _loadAppVersion = appVersionLoader ?? _loadPackageInfoVersion,
        _loadTemporaryDirectory =
            temporaryDirectoryLoader ?? getTemporaryDirectory;

  // ── Export ──────────────────────────────────────────────────────────────────

  /// Builds the JSON backup, writes it to a temp file, and hands it to the
  /// share sheet.
  Future<void> export() async {
    final json = await buildJsonString();
    final tmp = await _loadTemporaryDirectory();
    final file = File(p.join(tmp.path, 'toy_depderi_backup_${_fileTimestamp()}.json'));
    await file.writeAsString(json, encoding: utf8);
    await Share.shareXFiles([XFile(file.path)], text: 'Toý depderi backup');
  }

  String _fileTimestamp() => DateTime.now()
      .toUtc()
      .toIso8601String()
      .replaceAll(':', '-')
      .replaceAll('.', '-');

  /// Serializes every Toý table (except `license_state`) into a checksummed
  /// envelope JSON string.
  Future<String> buildJsonString() async {
    final data = {
      'households':
          (await _db.select(_db.households).get()).map(_householdMap).toList(),
      'toys': (await _db.select(_db.toys).get()).map(_toyMap).toList(),
      'people': (await _db.select(_db.people).get()).map(_personMap).toList(),
      'events': (await _db.select(_db.events).get()).map(_eventMap).toList(),
      'guest_invitations': (await _db.select(_db.guestInvitations).get())
          .map(_invitationMap)
          .toList(),
      'gifts': (await _db.select(_db.gifts).get()).map(_giftMap).toList(),
      'gift_items':
          (await _db.select(_db.giftItems).get()).map(_giftItemMap).toList(),
      'budget_categories': (await _db.select(_db.budgetCategories).get())
          .map(_budgetCategoryMap)
          .toList(),
      'expenses':
          (await _db.select(_db.expenses).get()).map(_expenseMap).toList(),
      'loans': (await _db.select(_db.loans).get()).map(_loanMap).toList(),
      'loan_payments': (await _db.select(_db.loanPayments).get())
          .map(_loanPaymentMap)
          .toList(),
      'tasks': (await _db.select(_db.tasks).get()).map(_taskMap).toList(),
      'app_settings':
          (await _db.select(_db.appSettings).get()).map(_settingsMap).toList(),
    };

    return jsonEncode({
      'schema_version': kBackupSchemaVersion,
      'app_version': await _resolveAppVersion(),
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'checksum_sha256': _checksumData(data),
      'data': data,
    });
  }

  // ── Import ──────────────────────────────────────────────────────────────────

  /// Picks a `.json` backup file and returns its path, or null if cancelled.
  Future<String?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return null;
    return result.files.single.path;
  }

  Future<BackupPreview> previewFromFile(String path) async {
    return previewFromJson(await File(path).readAsString());
  }

  Future<void> importFromFile(String path) async {
    await importJson(await File(path).readAsString());
  }

  Map<String, dynamic> _decodeValidatedEnvelope(String jsonStr) {
    final Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupParseException('Invalid JSON format');
    }

    final version = envelope['schema_version'] as int?;
    if (version == null || version > kBackupSchemaVersion) {
      throw BackupVersionException(
          'Backup schema v$version is newer than app supports (v$kBackupSchemaVersion)');
    }

    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};
    final checksum = envelope['checksum_sha256'] as String?;
    if (checksum != null && checksum != _checksumData(data)) {
      throw const BackupParseException('Backup checksum mismatch');
    }

    return envelope;
  }

  BackupPreview previewFromJson(String jsonStr) {
    final envelope = _decodeValidatedEnvelope(jsonStr);
    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};
    return BackupPreview(
      schemaVersion: envelope['schema_version'] as int,
      appVersion: envelope['app_version'] as String?,
      exportedAt: DateTime.tryParse(envelope['exported_at'] as String? ?? ''),
      people: _list(data, 'people').length,
      events: _list(data, 'events').length,
      guests: _list(data, 'guest_invitations').length,
      gifts: _list(data, 'gifts').length,
      expenses: _list(data, 'expenses').length,
      loans: _list(data, 'loans').length,
    );
  }

  /// Replaces all local data with the backup's contents.
  Future<void> importJson(String jsonStr) async {
    final envelope = _decodeValidatedEnvelope(jsonStr);
    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};

    await _db.transaction(() async {
      await _clearAllTables();
      await _insertCoreTables(data);
      await _insertSettings(data);
    });
  }

  Future<void> _clearAllTables() async {
    // Children → parents (FK order).
    await _db.delete(_db.loanPayments).go();
    await _db.delete(_db.loans).go();
    await _db.delete(_db.giftItems).go();
    await _db.delete(_db.gifts).go();
    await _db.delete(_db.guestInvitations).go();
    await _db.delete(_db.expenses).go();
    await _db.delete(_db.budgetCategories).go();
    await _db.delete(_db.tasks).go();
    await _db.delete(_db.events).go();
    await _db.delete(_db.people).go();
    await _db.delete(_db.toys).go();
    await _db.delete(_db.households).go();
  }

  Future<void> _insertCoreTables(Map<String, dynamic> data) async {
    // Parents → children (FK order).
    for (final m in _list(data, 'households')) {
      await _db.into(_db.households).insertOnConflictUpdate(_householdCompanion(m));
    }
    for (final m in _list(data, 'toys')) {
      await _db.into(_db.toys).insertOnConflictUpdate(_toyCompanion(m));
    }
    for (final m in _list(data, 'people')) {
      await _db.into(_db.people).insertOnConflictUpdate(_personCompanion(m));
    }
    for (final m in _list(data, 'events')) {
      await _db.into(_db.events).insertOnConflictUpdate(_eventCompanion(m));
    }
    for (final m in _list(data, 'budget_categories')) {
      await _db
          .into(_db.budgetCategories)
          .insertOnConflictUpdate(_budgetCategoryCompanion(m));
    }
    for (final m in _list(data, 'guest_invitations')) {
      await _db
          .into(_db.guestInvitations)
          .insertOnConflictUpdate(_invitationCompanion(m));
    }
    for (final m in _list(data, 'gifts')) {
      await _db.into(_db.gifts).insertOnConflictUpdate(_giftCompanion(m));
    }
    for (final m in _list(data, 'gift_items')) {
      await _db.into(_db.giftItems).insertOnConflictUpdate(_giftItemCompanion(m));
    }
    for (final m in _list(data, 'expenses')) {
      await _db.into(_db.expenses).insertOnConflictUpdate(_expenseCompanion(m));
    }
    for (final m in _list(data, 'loans')) {
      await _db.into(_db.loans).insertOnConflictUpdate(_loanCompanion(m));
    }
    for (final m in _list(data, 'loan_payments')) {
      await _db
          .into(_db.loanPayments)
          .insertOnConflictUpdate(_loanPaymentCompanion(m));
    }
    for (final m in _list(data, 'tasks')) {
      await _db.into(_db.tasks).insertOnConflictUpdate(_taskCompanion(m));
    }
  }

  Future<void> _insertSettings(Map<String, dynamic> data) async {
    final settingsList = _list(data, 'app_settings');
    if (settingsList.isNotEmpty) {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(_settingsCompanion(settingsList.first));
    }
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  Future<String> _resolveAppVersion() async {
    final appVersion = _appVersion;
    if (appVersion != null) return appVersion;
    return _loadAppVersion();
  }

  static Future<String> _loadPackageInfoVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (info.buildNumber.isEmpty) return info.version;
    return '${info.version}+${info.buildNumber}';
  }

  String _checksumData(Map<String, dynamic> data) {
    return sha256.convert(utf8.encode(jsonEncode(data))).toString();
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> data, String key) {
    final raw = data[key];
    if (raw == null) return [];
    return (raw as List).cast<Map<String, dynamic>>();
  }

  String? _iso(DateTime? v) => v?.toUtc().toIso8601String();
  DateTime? _parseDate(dynamic v) =>
      v == null ? null : DateTime.parse(v as String);
  DateTime _requireDate(dynamic v) => DateTime.parse(v as String);

  // ── Row → Map ─────────────────────────────────────────────────────────────

  Map<String, dynamic> _householdMap(HouseholdRow r) => {
        'id': r.id,
        'name': r.name,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _toyMap(ToyRow r) => {
        'id': r.id,
        'household_id': r.householdId,
        'title': r.title,
        'bride_name': r.brideName,
        'groom_name': r.groomName,
        'start_date': _iso(r.startDate),
        'end_date': _iso(r.endDate),
        'is_active': r.isActive,
        'celebration_kind': r.celebrationKind,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _personMap(PersonRow r) => {
        'id': r.id,
        'household_id': r.householdId,
        'full_name': r.fullName,
        'phone': r.phone,
        'relation': r.relation,
        'note': r.note,
        'is_deleted': r.isDeleted,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _eventMap(EventRow r) => {
        'id': r.id,
        'toy_id': r.toyId,
        'name': r.name,
        'scheduled_date': _iso(r.scheduledDate),
        'venue': r.venue,
        'side': r.side,
        'sort_order': r.sortOrder,
        'is_archived': r.isArchived,
        'note': r.note,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _invitationMap(GuestInvitationRow r) => {
        'id': r.id,
        'event_id': r.eventId,
        'person_id': r.personId,
        'status': r.status,
        'party_size': r.partySize,
        'table_number': r.tableNumber,
        'note': r.note,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _giftMap(GiftRow r) => {
        'id': r.id,
        'person_id': r.personId,
        'direction': r.direction,
        'event_id': r.eventId,
        'occasion': r.occasion,
        'cash_amount': r.cashAmount,
        'currency': r.currency,
        'gift_date': _iso(r.giftDate),
        'note': r.note,
        'is_deleted': r.isDeleted,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _giftItemMap(GiftItemRow r) => {
        'id': r.id,
        'gift_id': r.giftId,
        'item_type': r.itemType,
        'quantity': r.quantity,
        'note': r.note,
        'created_at': _iso(r.createdAt),
      };

  Map<String, dynamic> _budgetCategoryMap(BudgetCategoryRow r) => {
        'id': r.id,
        'toy_id': r.toyId,
        'name': r.name,
        'planned_amount': r.plannedAmount,
        'currency': r.currency,
        'sort_order': r.sortOrder,
        'is_archived': r.isArchived,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _expenseMap(ExpenseRow r) => {
        'id': r.id,
        'category_id': r.categoryId,
        'event_id': r.eventId,
        'amount': r.amount,
        'currency': r.currency,
        'payee': r.payee,
        'spent_date': _iso(r.spentDate),
        'note': r.note,
        'is_deleted': r.isDeleted,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _loanMap(LoanRow r) => {
        'id': r.id,
        'toy_id': r.toyId,
        'person_id': r.personId,
        'direction': r.direction,
        'amount': r.amount,
        'currency': r.currency,
        'date_taken': _iso(r.dateTaken),
        'due_date': _iso(r.dueDate),
        'note': r.note,
        'is_deleted': r.isDeleted,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _loanPaymentMap(LoanPaymentRow r) => {
        'id': r.id,
        'loan_id': r.loanId,
        'amount': r.amount,
        'paid_date': _iso(r.paidDate),
        'note': r.note,
        'created_at': _iso(r.createdAt),
      };

  Map<String, dynamic> _taskMap(TaskRow r) => {
        'id': r.id,
        'toy_id': r.toyId,
        'event_id': r.eventId,
        'title': r.title,
        'due_date': _iso(r.dueDate),
        'assignee': r.assignee,
        'is_done': r.isDone,
        'sort_order': r.sortOrder,
        'created_at': _iso(r.createdAt),
        'updated_at': _iso(r.updatedAt),
      };

  Map<String, dynamic> _settingsMap(AppSettingsRow r) => {
        'id': r.id,
        'display_currency': r.displayCurrency,
        'default_currency': r.defaultCurrency,
        'default_rate': r.defaultRate,
        'pin_enabled': r.pinEnabled,
        'auto_apply_credit_balance': r.autoApplyCreditBalance,
        'language': r.language,
        'cloud_enabled': r.cloudEnabled,
        'expenses_enabled': r.expensesEnabled,
        'user_name': r.userName,
        'kassa_enabled': r.kassaEnabled,
        'opening_cash_tmt': r.openingCashTmt,
        'last_backup_at': _iso(r.lastBackupAt),
        'last_backup_location': r.lastBackupLocation,
      };

  // ── Map → Companion ─────────────────────────────────────────────────────────

  HouseholdsCompanion _householdCompanion(Map<String, dynamic> m) =>
      HouseholdsCompanion(
        id: Value(m['id'] as String),
        name: Value(m['name'] as String?),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  ToysCompanion _toyCompanion(Map<String, dynamic> m) => ToysCompanion(
        id: Value(m['id'] as String),
        householdId: Value(m['household_id'] as String),
        title: Value(m['title'] as String),
        brideName: Value(m['bride_name'] as String?),
        groomName: Value(m['groom_name'] as String?),
        startDate: Value(_parseDate(m['start_date'])),
        endDate: Value(_parseDate(m['end_date'])),
        isActive: Value((m['is_active'] as bool?) ?? true),
        celebrationKind: Value(m['celebration_kind'] as String?),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  PeopleCompanion _personCompanion(Map<String, dynamic> m) => PeopleCompanion(
        id: Value(m['id'] as String),
        householdId: Value(m['household_id'] as String),
        fullName: Value(m['full_name'] as String),
        phone: Value(m['phone'] as String?),
        relation: Value(m['relation'] as String?),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  EventsCompanion _eventCompanion(Map<String, dynamic> m) => EventsCompanion(
        id: Value(m['id'] as String),
        toyId: Value(m['toy_id'] as String),
        name: Value(m['name'] as String),
        scheduledDate: Value(_parseDate(m['scheduled_date'])),
        venue: Value(m['venue'] as String?),
        side: Value(m['side'] as String?),
        sortOrder: Value((m['sort_order'] as int?) ?? 0),
        isArchived: Value((m['is_archived'] as bool?) ?? false),
        note: Value(m['note'] as String?),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  GuestInvitationsCompanion _invitationCompanion(Map<String, dynamic> m) =>
      GuestInvitationsCompanion(
        id: Value(m['id'] as String),
        eventId: Value(m['event_id'] as String),
        personId: Value(m['person_id'] as String),
        status: Value((m['status'] as String?) ?? 'invited'),
        partySize: Value((m['party_size'] as int?) ?? 1),
        tableNumber: Value((m['table_number'] as num?)?.toInt()),
        note: Value(m['note'] as String?),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  GiftsCompanion _giftCompanion(Map<String, dynamic> m) => GiftsCompanion(
        id: Value(m['id'] as String),
        personId: Value(m['person_id'] as String),
        direction: Value(m['direction'] as String),
        eventId: Value(m['event_id'] as String?),
        occasion: Value(m['occasion'] as String?),
        cashAmount: Value((m['cash_amount'] as num?)?.toInt() ?? 0),
        currency: Value((m['currency'] as String?) ?? 'TMT'),
        giftDate: Value(_requireDate(m['gift_date'])),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  GiftItemsCompanion _giftItemCompanion(Map<String, dynamic> m) =>
      GiftItemsCompanion(
        id: Value(m['id'] as String),
        giftId: Value(m['gift_id'] as String),
        itemType: Value(m['item_type'] as String),
        quantity: Value((m['quantity'] as int?) ?? 1),
        note: Value(m['note'] as String?),
        createdAt: Value(_requireDate(m['created_at'])),
      );

  BudgetCategoriesCompanion _budgetCategoryCompanion(Map<String, dynamic> m) =>
      BudgetCategoriesCompanion(
        id: Value(m['id'] as String),
        toyId: Value(m['toy_id'] as String),
        name: Value(m['name'] as String),
        plannedAmount: Value((m['planned_amount'] as num?)?.toInt() ?? 0),
        currency: Value((m['currency'] as String?) ?? 'TMT'),
        sortOrder: Value((m['sort_order'] as int?) ?? 0),
        isArchived: Value((m['is_archived'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  ExpensesCompanion _expenseCompanion(Map<String, dynamic> m) =>
      ExpensesCompanion(
        id: Value(m['id'] as String),
        categoryId: Value(m['category_id'] as String),
        eventId: Value(m['event_id'] as String?),
        amount: Value((m['amount'] as num).toInt()),
        currency: Value((m['currency'] as String?) ?? 'TMT'),
        payee: Value(m['payee'] as String?),
        spentDate: Value(_requireDate(m['spent_date'])),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  LoansCompanion _loanCompanion(Map<String, dynamic> m) => LoansCompanion(
        id: Value(m['id'] as String),
        toyId: Value(m['toy_id'] as String?),
        personId: Value(m['person_id'] as String),
        direction: Value((m['direction'] as String?) ?? 'borrowed'),
        amount: Value((m['amount'] as num).toInt()),
        currency: Value((m['currency'] as String?) ?? 'TMT'),
        dateTaken: Value(_requireDate(m['date_taken'])),
        dueDate: Value(_parseDate(m['due_date'])),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  LoanPaymentsCompanion _loanPaymentCompanion(Map<String, dynamic> m) =>
      LoanPaymentsCompanion(
        id: Value(m['id'] as String),
        loanId: Value(m['loan_id'] as String),
        amount: Value((m['amount'] as num).toInt()),
        paidDate: Value(_requireDate(m['paid_date'])),
        note: Value(m['note'] as String?),
        createdAt: Value(_requireDate(m['created_at'])),
      );

  TasksCompanion _taskCompanion(Map<String, dynamic> m) => TasksCompanion(
        id: Value(m['id'] as String),
        toyId: Value(m['toy_id'] as String),
        eventId: Value(m['event_id'] as String?),
        title: Value(m['title'] as String),
        dueDate: Value(_parseDate(m['due_date'])),
        assignee: Value(m['assignee'] as String?),
        isDone: Value((m['is_done'] as bool?) ?? false),
        sortOrder: Value((m['sort_order'] as int?) ?? 0),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  AppSettingsCompanion _settingsCompanion(Map<String, dynamic> m) =>
      AppSettingsCompanion(
        id: Value(m['id'] as int? ?? 1),
        displayCurrency: Value((m['display_currency'] as String?) ?? 'TMT'),
        defaultCurrency: Value((m['default_currency'] as String?) ?? 'TMT'),
        defaultRate: Value((m['default_rate'] as num?)?.toDouble() ?? 20.0),
        pinEnabled: Value((m['pin_enabled'] as bool?) ?? false),
        autoApplyCreditBalance:
            Value((m['auto_apply_credit_balance'] as bool?) ?? false),
        language: Value((m['language'] as String?) ?? 'tk'),
        cloudEnabled: Value((m['cloud_enabled'] as bool?) ?? false),
        expensesEnabled: Value((m['expenses_enabled'] as bool?) ?? true),
        userName: Value(m['user_name'] as String?),
        kassaEnabled: Value((m['kassa_enabled'] as bool?) ?? true),
        openingCashTmt: Value((m['opening_cash_tmt'] as num?)?.toInt() ?? 0),
        lastBackupAt: Value(_parseDate(m['last_backup_at'])),
        lastBackupLocation: Value(m['last_backup_location'] as String?),
      );
}

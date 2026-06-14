import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

part 'app_database.g.dart';

// ─── TABLE DEFINITIONS ────────────────────────────────────────────────────────

@DataClassName('ContactRow')
class Contacts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get type => text()(); // customer | supplier | both
  TextColumn get note => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  // TODO: used by planned sync conflict resolution; keep until sync design lands.
  DateTimeColumn get localUpdatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EntryRow')
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get contactId => text().nullable().references(Contacts, #id)();
  TextColumn get entryType => text()(); // receivable | payable
  IntColumn get amount => integer()();
  TextColumn get currency => text()(); // TMT | USD
  RealColumn get rate => real()();
  IntColumn get amountTmt => integer()();
  IntColumn get amountUsd => integer()();
  TextColumn get settlementType => text()(); // cash | due | mixed | dueCash
  DateTimeColumn get entryDate => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // True when this row was soft-deleted as a side effect of deleting its
  // contact, so a contact restore can revive exactly that set.
  BoolColumn get cascadeDeleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  // TODO: used by planned sync conflict resolution; keep until sync design lands.
  DateTimeColumn get localUpdatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PaymentRow')
class Payments extends Table {
  TextColumn get id => text()();
  TextColumn get contactId => text().references(Contacts, #id)();
  TextColumn get paymentDirection => text()(); // received | sent
  IntColumn get amount => integer()();
  TextColumn get currency => text()();
  RealColumn get rate => real()();
  IntColumn get amountTmt => integer()();
  IntColumn get amountUsd => integer()();
  TextColumn get method => text()(); // cash | bank | mixed | goods | forgiven
  DateTimeColumn get paymentDate => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // See Entries.cascadeDeleted.
  BoolColumn get cascadeDeleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  // TODO: used by planned sync conflict resolution; keep until sync design lands.
  DateTimeColumn get localUpdatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PaymentAllocationRow')
class PaymentAllocations extends Table {
  TextColumn get id => text()();
  TextColumn get paymentId => text().references(Payments, #id)();
  TextColumn get entryId => text().references(Entries, #id)();
  IntColumn get appliedAmountEntryCurrency => integer()();
  IntColumn get appliedAmountTmt => integer()();
  IntColumn get appliedAmountUsd => integer()();
  RealColumn get appliedRate => real()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CreditBalanceRow')
class CreditBalances extends Table {
  TextColumn get id => text()();
  TextColumn get contactId => text().references(Contacts, #id)();
  TextColumn get sourcePaymentId => text().references(Payments, #id)();
  TextColumn get currency => text()();
  RealColumn get rate => real()();
  IntColumn get originalAmount => integer()();
  IntColumn get remainingAmount => integer()();
  IntColumn get amountTmt => integer()();
  IntColumn get amountUsd => integer()();
  TextColumn get creditType => text()(); // overpayment | advance
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get displayCurrency => text().withDefault(const Constant('TMT'))();
  TextColumn get defaultCurrency => text().withDefault(const Constant('TMT'))();
  RealColumn get defaultRate => real().withDefault(const Constant(20.0))();
  BoolColumn get pinEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get pinHash => text().nullable()();
  BoolColumn get autoApplyCreditBalance =>
      boolean().withDefault(const Constant(false))();
  TextColumn get language => text().withDefault(const Constant('tk'))();
  BoolColumn get cloudEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get expensesEnabled =>
      boolean().withDefault(const Constant(true))();

  TextColumn get userName => text().nullable()();

  // Kassa (cash book). Enabled by default; opening balance in TMT cents.
  BoolColumn get kassaEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get openingCashTmt => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LicenseStateRow')
class LicenseState extends Table {
  IntColumn get id => integer()();
  BoolColumn get manualEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get voiceEnabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get lastVerifiedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get tokenHash => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExpenseCategoriesRow')
class ExpenseCategories extends Table {
  TextColumn get id => text()();
  TextColumn get presetKey => text().nullable()();
  TextColumn get customName => text().nullable()();
  TextColumn get iconKey => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get localUpdatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ExpensesRow')
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(ExpenseCategories, #id)();
  IntColumn get amount => integer()();
  TextColumn get currency => text()();
  RealColumn get rate => real()();
  IntColumn get amountTmt => integer()();
  IntColumn get amountUsd => integer()();
  TextColumn get method => text().withDefault(const Constant('cash'))();
  BoolColumn get paidFromCash => boolean().withDefault(const Constant(true))();
  DateTimeColumn get expenseDate => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get cascadeDeleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get localUpdatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CashAdjustmentRow')
class CashAdjustments extends Table {
  TextColumn get id => text()();
  TextColumn get direction => text()(); // in | out
  RealColumn get rate => real()();
  IntColumn get amountTmt => integer()();
  IntColumn get amountUsd => integer()();
  DateTimeColumn get adjustmentDate => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuickCaptureRow')
class QuickCaptures extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // voice | photo | text
  TextColumn get filePath => text()();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))(); // pending | done
  TextColumn get note => text().nullable()();
  TextColumn get linkedRecordId => text().nullable()();
  TextColumn get linkedRecordType =>
      text().nullable()(); // entry | payment | expense
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecordAttachmentRow')
class RecordAttachments extends Table {
  TextColumn get id => text()();
  TextColumn get recordType =>
      text()(); // entry | payment | expense | cash_adjustment
  TextColumn get recordId => text()();
  TextColumn get kind => text()(); // image | document
  TextColumn get fileName => text()();
  TextColumn get filePath => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get fileSize => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── DATABASE ─────────────────────────────────────────────────────────────────

@DriftDatabase(tables: [
  Contacts,
  Entries,
  Payments,
  PaymentAllocations,
  CreditBalances,
  AppSettings,
  LicenseState,
  ExpenseCategories,
  Expenses,
  CashAdjustments,
  QuickCaptures,
  RecordAttachments,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIntegrityTriggers();
          await _seedExpensePresetsIdempotently();
          // Indexes for query performance
          await customStatement(
              'CREATE INDEX idx_entries_contact_status ON entries(contact_id, status)');
          await customStatement(
              'CREATE INDEX idx_entries_due_status ON entries(due_date, status)');
          await customStatement(
              'CREATE INDEX idx_payments_contact ON payments(contact_id)');
          await customStatement(
              'CREATE INDEX idx_credit_contact_status ON credit_balances(contact_id, status)');
          await customStatement(
              'CREATE INDEX idx_allocations_payment ON payment_allocations(payment_id)');
          await customStatement(
              'CREATE INDEX idx_allocations_entry ON payment_allocations(entry_id)');
          await customStatement(
              'CREATE INDEX idx_expenses_category ON expenses(category_id)');
          await customStatement(
              'CREATE INDEX idx_expenses_date ON expenses(expense_date)');
          await customStatement(
              'CREATE INDEX idx_attachments_record ON record_attachments(record_type, record_id)');
        },
        onUpgrade: (m, from, to) async {
          if (from == 1 && to >= 2) {
            await transaction(() async {
              await _migrateMoneyColumnsToCents(
                tableName: 'entries',
                columns: ['amount', 'amount_tmt', 'amount_usd'],
              );
              await _migrateMoneyColumnsToCents(
                tableName: 'payments',
                columns: ['amount', 'amount_tmt', 'amount_usd'],
              );
              await _migrateMoneyColumnsToCents(
                tableName: 'payment_allocations',
                columns: [
                  'applied_amount_entry_currency',
                  'applied_amount_tmt',
                  'applied_amount_usd',
                ],
              );
              await _migrateMoneyColumnsToCents(
                tableName: 'credit_balances',
                columns: [
                  'original_amount',
                  'remaining_amount',
                  'amount_tmt',
                  'amount_usd',
                ],
              );
            });
          }
          if (from < 4) {
            if (!await _columnExists('entries', 'cascade_deleted')) {
              await m.addColumn(entries, entries.cascadeDeleted);
            }
            if (!await _columnExists('payments', 'cascade_deleted')) {
              await m.addColumn(payments, payments.cascadeDeleted);
            }
          }
          if (from < 5) {
            if (!await _tableExists('expense_categories')) {
              await m.createTable(expenseCategories);
            }
            if (!await _tableExists('expenses')) {
              await m.createTable(expenses);
            }
            await _seedExpensePresetsIdempotently();
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_expenses_category ON expenses(category_id)');
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses(expense_date)');
          }
          if (from < 6) {
            if (!await _columnExists('app_settings', 'expenses_enabled')) {
              await m.addColumn(appSettings, appSettings.expensesEnabled);
            }
          }
          if (from < 7) {
            if (!await _columnExists('app_settings', 'user_name')) {
              await m.addColumn(appSettings, appSettings.userName);
            }
          }
          if (from < 8) {
            if (!await _tableExists('cash_adjustments')) {
              await m.createTable(cashAdjustments);
            }
            if (!await _columnExists('app_settings', 'kassa_enabled')) {
              await m.addColumn(appSettings, appSettings.kassaEnabled);
            }
            if (!await _columnExists('app_settings', 'opening_cash_tmt')) {
              await m.addColumn(appSettings, appSettings.openingCashTmt);
            }
          }
          if (from < 9) {
            if (!await _tableExists('quick_captures')) {
              await m.createTable(quickCaptures);
            }
          }
          if (from < 13) {
            await _makeEntryContactNullable();
          }
          if (from < 14) {
            if (!await _tableExists('record_attachments')) {
              await m.createTable(recordAttachments);
            }
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_attachments_record ON record_attachments(record_type, record_id)');
          }
          await _createIntegrityTriggers();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<bool> _tableExists(String tableName) async {
    final rows = await customSelect(
      'SELECT 1 FROM sqlite_master WHERE type = ? AND name = ? LIMIT 1',
      variables: [const Variable<String>('table'), Variable<String>(tableName)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<bool> _columnExists(String tableName, String columnName) async {
    final rows = await customSelect(
      'SELECT 1 FROM pragma_table_info(?) WHERE name = ? LIMIT 1',
      variables: [Variable<String>(tableName), Variable<String>(columnName)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> _migrateMoneyColumnsToCents({
    required String tableName,
    required List<String> columns,
  }) async {
    for (final column in columns) {
      final centsColumn = '${column}_cents';
      await customStatement(
        'ALTER TABLE $tableName ADD COLUMN $centsColumn INTEGER NOT NULL DEFAULT 0',
      );
      await customStatement(
        'UPDATE $tableName SET $centsColumn = CAST($column * 100 AS INTEGER)',
      );
      await customStatement('ALTER TABLE $tableName DROP COLUMN $column');
      await customStatement(
        'ALTER TABLE $tableName RENAME COLUMN $centsColumn TO $column',
      );
    }
  }

  Future<void> _makeEntryContactNullable() async {
    final cascadeDeletedSelect =
        await _columnExists('entries', 'cascade_deleted')
            ? 'cascade_deleted'
            : '0';
    await customStatement('PRAGMA foreign_keys = OFF');
    await customStatement('''
CREATE TABLE entries_new (
  id TEXT NOT NULL PRIMARY KEY,
  contact_id TEXT NULL REFERENCES contacts(id),
  entry_type TEXT NOT NULL,
  amount INTEGER NOT NULL,
  currency TEXT NOT NULL,
  rate REAL NOT NULL,
  amount_tmt INTEGER NOT NULL,
  amount_usd INTEGER NOT NULL,
  settlement_type TEXT NOT NULL,
  entry_date INTEGER NOT NULL,
  due_date INTEGER NULL,
  note TEXT NULL,
  status TEXT NOT NULL DEFAULT 'open',
  is_deleted INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER NULL,
  cascade_deleted INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  local_updated_at INTEGER NOT NULL
)
''');
    await customStatement('''
INSERT INTO entries_new (
  id, contact_id, entry_type, amount, currency, rate, amount_tmt, amount_usd,
  settlement_type, entry_date, due_date, note, status, is_deleted, deleted_at,
  cascade_deleted, created_at, updated_at, local_updated_at
)
SELECT
  id, contact_id, entry_type, amount, currency, rate, amount_tmt, amount_usd,
  settlement_type, entry_date, due_date, note, status, is_deleted, deleted_at,
  $cascadeDeletedSelect, created_at, updated_at, local_updated_at
FROM entries
''');
    await customStatement('DROP TABLE entries');
    await customStatement('ALTER TABLE entries_new RENAME TO entries');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_entries_contact_status ON entries(contact_id, status)');
    await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_entries_due_status ON entries(due_date, status)');
    await customStatement('PRAGMA foreign_keys = ON');
  }

  Future<void> _createIntegrityTriggers() async {
    await _createIntegrityTrigger(
      tableName: 'contacts',
      condition: "NEW.type NOT IN ('customer', 'supplier', 'both')",
    );
    await _createIntegrityTrigger(
      tableName: 'entries',
      condition: '''
NEW.entry_type NOT IN ('receivable', 'payable')
OR NEW.amount <= 0
OR NEW.currency NOT IN ('TMT', 'USD')
OR NEW.rate <= 0
OR NEW.amount_tmt < 0
OR NEW.amount_usd < 0
OR NEW.settlement_type NOT IN ('cash', 'due', 'mixed', 'dueCash')
OR (NEW.contact_id IS NULL AND NEW.settlement_type != 'cash')
OR NEW.status NOT IN ('open', 'partial', 'closed', 'overpaid')
''',
    );
    await _createIntegrityTrigger(
      tableName: 'payments',
      condition: '''
NEW.payment_direction NOT IN ('received', 'sent')
OR NEW.amount <= 0
OR NEW.currency NOT IN ('TMT', 'USD')
OR NEW.rate <= 0
OR NEW.amount_tmt < 0
OR NEW.amount_usd < 0
OR NEW.method NOT IN ('cash', 'bank', 'mixed', 'goods', 'forgiven')
''',
    );
    await _createIntegrityTrigger(
      tableName: 'payment_allocations',
      condition: '''
NEW.applied_amount_entry_currency <= 0
OR NEW.applied_amount_tmt < 0
OR NEW.applied_amount_usd < 0
OR NEW.applied_rate <= 0
''',
    );
    await _createIntegrityTrigger(
      tableName: 'credit_balances',
      condition: '''
NEW.currency NOT IN ('TMT', 'USD')
OR NEW.rate <= 0
OR NEW.original_amount <= 0
OR NEW.remaining_amount < 0
OR NEW.remaining_amount > NEW.original_amount
OR NEW.amount_tmt < 0
OR NEW.amount_usd < 0
OR NEW.credit_type NOT IN ('overpayment', 'advance')
OR NEW.status NOT IN ('open', 'used', 'partial')
''',
    );
    await _createIntegrityTrigger(
      tableName: 'app_settings',
      condition: '''
NEW.display_currency NOT IN ('TMT', 'USD')
OR NEW.default_currency NOT IN ('TMT', 'USD')
OR NEW.default_rate <= 0
OR NEW.language NOT IN ('tk', 'ru')
''',
    );
    await _createIntegrityTrigger(
      tableName: 'expenses',
      condition: '''
NEW.amount <= 0
OR NEW.currency NOT IN ('TMT', 'USD')
OR NEW.rate <= 0
OR NEW.amount_tmt < 0
OR NEW.amount_usd < 0
OR NEW.method NOT IN ('cash', 'bank')
''',
    );
    await _createIntegrityTrigger(
      tableName: 'expense_categories',
      condition: '''
(NEW.preset_key IS NULL AND NEW.custom_name IS NULL)
OR (NEW.preset_key IS NOT NULL AND NEW.custom_name IS NOT NULL)
''',
    );
    await _createIntegrityTrigger(
      tableName: 'cash_adjustments',
      condition: '''
NEW.direction NOT IN ('in', 'out')
OR NEW.rate <= 0
OR NEW.amount_tmt < 0
OR NEW.amount_usd < 0
''',
    );
    await _createIntegrityTrigger(
      tableName: 'quick_captures',
      condition: '''
NEW.kind NOT IN ('voice', 'photo', 'text')
OR NEW.status NOT IN ('pending', 'done')
OR (NEW.kind = 'voice' AND NEW.duration_ms IS NOT NULL AND NEW.duration_ms <= 0)
''',
    );
    await _createIntegrityTrigger(
      tableName: 'record_attachments',
      condition: '''
NEW.record_type NOT IN ('entry', 'payment', 'expense', 'cash_adjustment')
OR NEW.kind NOT IN ('image', 'document')
OR NEW.file_size < 0
''',
    );
  }

  Future<void> _createIntegrityTrigger({
    required String tableName,
    required String condition,
  }) async {
    for (final operation in ['INSERT', 'UPDATE']) {
      final triggerName = '${tableName}_integrity_${operation.toLowerCase()}';
      await customStatement('DROP TRIGGER IF EXISTS $triggerName');
      await customStatement('''
CREATE TRIGGER $triggerName
BEFORE $operation ON $tableName
WHEN $condition
BEGIN
  SELECT RAISE(ABORT, '$tableName integrity check failed');
END
''');
    }
  }

  Future<void> _seedExpensePresetsIdempotently() async {
    final presets = [
      (
        id: 'cat-rent',
        presetKey: 'rent',
        iconKey: 'icon_rent',
        sortOrder: 1,
      ),
      (
        id: 'cat-transport',
        presetKey: 'transport',
        iconKey: 'icon_transport',
        sortOrder: 2,
      ),
      (
        id: 'cat-utilities',
        presetKey: 'utilities',
        iconKey: 'icon_utilities',
        sortOrder: 3,
      ),
      // 'wages' and 'goods' removed: owing wages or buying goods on credit is a
      // payable (bergi) tracked as a ledger entry on a contact, not a
      // counterparty-less expense. Existing users keep their seeded rows
      // (grandfathered — insertOnConflictUpdate never deletes); new installs
      // simply don't get them.
      (
        id: 'cat-food',
        presetKey: 'food',
        iconKey: 'icon_food',
        sortOrder: 4,
      ),
      (
        id: 'cat-communication',
        presetKey: 'communication',
        iconKey: 'icon_communication',
        sortOrder: 5,
      ),
      (
        id: 'cat-other',
        presetKey: 'other',
        iconKey: 'icon_other',
        sortOrder: 6,
      ),
    ];

    final now = DateTime.now();
    for (final preset in presets) {
      // Insert or ignore if already present (idempotent)
      await into(expenseCategories).insertOnConflictUpdate(
        ExpenseCategoriesCompanion(
          id: Value(preset.id),
          presetKey: Value(preset.presetKey),
          customName: const Value(null),
          iconKey: Value(preset.iconKey),
          sortOrder: Value(preset.sortOrder),
          isArchived: const Value(false),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'hasapcy.db'));
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    return NativeDatabase.createInBackground(file);
  });
}

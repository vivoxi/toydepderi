import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  group('Expenses schema v5', () {
    test('migrates v2 database to v5 before creating expense triggers',
        () async {
      final db = AppDatabase.forTesting(_legacyV2Executor());
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      expect(categories.length, 6);
      expect(await db.select(db.expenses).get(), isEmpty);

      final now = DateTime.now();
      await db.into(db.expenses).insert(
            ExpensesCompanion(
              id: const Value('exp-after-upgrade'),
              categoryId: Value(categories.first.id),
              amount: const Value(1000),
              currency: const Value('TMT'),
              rate: const Value(20),
              amountTmt: const Value(1000),
              amountUsd: const Value(50),
              expenseDate: Value(now),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );

      await expectLater(
        db.into(db.expenses).insert(
              ExpensesCompanion(
                id: const Value('exp-bad-after-upgrade'),
                categoryId: Value(categories.first.id),
                amount: const Value(1000),
                currency: const Value('EUR'),
                rate: const Value(20),
                amountTmt: const Value(1000),
                amountUsd: const Value(50),
                expenseDate: Value(now),
                createdAt: Value(now),
                updatedAt: Value(now),
                localUpdatedAt: Value(now),
              ),
            ),
        throwsA(anything),
      );
    });

    test('migrates half-upgraded v2 database with existing expense tables',
        () async {
      final db = AppDatabase.forTesting(
        _legacyV2Executor(withExpenseTables: true),
      );
      addTearDown(db.close);

      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), db.schemaVersion);

      final categories = await db.select(db.expenseCategories).get();
      expect(categories.length, 6);
      expect(await db.select(db.expenses).get(), isEmpty);
    });

    test('creates ExpenseCategories and Expenses tables on fresh schema',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Tables should exist
      final categoryCount = await db.select(db.expenseCategories).get();
      expect(categoryCount, isNotEmpty);
      final expenseCount = await db.select(db.expenses).get();
      expect(expenseCount, isEmpty);
    });

    test('seeds 6 preset categories idempotently', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      expect(categories.length, 6);

      // Check all presets are present (wages/goods removed — they are payables,
      // tracked as ledger entries, not expenses).
      final presetKeys = categories
          .where((c) => c.presetKey != null)
          .map((c) => c.presetKey)
          .toSet();
      expect(presetKeys, {
        'rent',
        'transport',
        'utilities',
        'food',
        'communication',
        'other',
      });
    });

    test('seeding categories twice yields exactly 6 (idempotent)', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Create fresh db (seeding happens in onCreate)
      var categories = await db.select(db.expenseCategories).get();
      final firstCount = categories.length;

      // Try inserting the same presets again (should be idempotent)
      // This mimics what happens in onUpgrade v4->v5
      for (final preset in _expensePresets()) {
        await db.into(db.expenseCategories).insertOnConflictUpdate(
              ExpenseCategoriesCompanion(
                id: Value(preset.id),
                presetKey: Value(preset.presetKey),
                customName: const Value(null),
                iconKey: Value(preset.iconKey),
                sortOrder: Value(preset.sortOrder),
                isArchived: const Value(false),
                createdAt: Value(DateTime.now()),
                updatedAt: Value(DateTime.now()),
                localUpdatedAt: Value(DateTime.now()),
              ),
            );
      }

      categories = await db.select(db.expenseCategories).get();
      expect(categories.length, firstCount);
      expect(categories.length, 6);
    });

    test('Expense columns are correct type and have proper defaults', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Get the first category to reference
      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;

      final now = DateTime.now();
      await db.into(db.expenses).insert(
            ExpensesCompanion(
              id: const Value('exp-1'),
              categoryId: Value(category.id),
              amount: const Value(50000), // 500 TMT in cents
              currency: const Value('TMT'),
              rate: const Value(20.0),
              amountTmt: const Value(50000),
              amountUsd: const Value(2500),
              method: const Value('cash'),
              expenseDate: Value(now),
              note: const Value('Test note'),
              isDeleted: const Value(false),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );

      final rows = await db.select(db.expenses).get();
      expect(rows.length, 1);
      final row = rows.first;
      expect(row.id, 'exp-1');
      expect(row.amount, 50000);
      expect(row.currency, 'TMT');
      expect(row.amountTmt, 50000);
      expect(row.amountUsd, 2500);
      expect(row.isDeleted, false);
      expect(row.deletedAt, null);
    });

    test('rejects invalid expense currency via integrity trigger', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;
      final now = DateTime.now();

      await expectLater(
        db.into(db.expenses).insert(
              ExpensesCompanion(
                id: const Value('exp-bad'),
                categoryId: Value(category.id),
                amount: const Value(50000),
                currency: const Value('EUR'), // Invalid
                rate: const Value(20.0),
                amountTmt: const Value(50000),
                amountUsd: const Value(2500),
                method: const Value('cash'),
                expenseDate: Value(now),
                isDeleted: const Value(false),
                createdAt: Value(now),
                updatedAt: Value(now),
                localUpdatedAt: Value(now),
              ),
            ),
        throwsA(anything),
      );
    });

    test('rejects non-positive amount via integrity trigger', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;
      final now = DateTime.now();

      await expectLater(
        db.into(db.expenses).insert(
              ExpensesCompanion(
                id: const Value('exp-bad'),
                categoryId: Value(category.id),
                amount: const Value(0), // Invalid: must be > 0
                currency: const Value('TMT'),
                rate: const Value(20.0),
                amountTmt: const Value(0),
                amountUsd: const Value(0),
                method: const Value('cash'),
                expenseDate: Value(now),
                isDeleted: const Value(false),
                createdAt: Value(now),
                updatedAt: Value(now),
                localUpdatedAt: Value(now),
              ),
            ),
        throwsA(anything),
      );
    });

    test('rejects zero or negative rate via integrity trigger', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;
      final now = DateTime.now();

      await expectLater(
        db.into(db.expenses).insert(
              ExpensesCompanion(
                id: const Value('exp-bad'),
                categoryId: Value(category.id),
                amount: const Value(50000),
                currency: const Value('TMT'),
                rate: const Value(0), // Invalid
                amountTmt: const Value(50000),
                amountUsd: const Value(2500),
                method: const Value('cash'),
                expenseDate: Value(now),
                isDeleted: const Value(false),
                createdAt: Value(now),
                updatedAt: Value(now),
                localUpdatedAt: Value(now),
              ),
            ),
        throwsA(anything),
      );
    });

    test('method defaults to cash and rejects invalid values', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;
      final now = DateTime.now();

      // Test 1: method defaults to 'cash' when not provided
      await db.into(db.expenses).insert(
            ExpensesCompanion(
              id: const Value('exp-default-method'),
              categoryId: Value(category.id),
              amount: const Value(50000),
              currency: const Value('TMT'),
              rate: const Value(20.0),
              amountTmt: const Value(50000),
              amountUsd: const Value(2500),
              expenseDate: Value(now),
              isDeleted: const Value(false),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );

      var rows = await db.select(db.expenses).get();
      expect(rows.first.method, 'cash');

      // Test 2: method can be set to 'bank'
      await db.into(db.expenses).insert(
            ExpensesCompanion(
              id: const Value('exp-bank-method'),
              categoryId: Value(category.id),
              amount: const Value(75000),
              currency: const Value('TMT'),
              rate: const Value(20.0),
              amountTmt: const Value(75000),
              amountUsd: const Value(3750),
              method: const Value('bank'),
              expenseDate: Value(now),
              isDeleted: const Value(false),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );

      rows = await (db.select(db.expenses)
            ..where((e) => e.id.equals('exp-bank-method')))
          .get();
      expect(rows.first.method, 'bank');

      // Test 3: invalid method is rejected
      await expectLater(
        db.into(db.expenses).insert(
              ExpensesCompanion(
                id: const Value('exp-bad-method'),
                categoryId: Value(category.id),
                amount: const Value(50000),
                currency: const Value('TMT'),
                rate: const Value(20.0),
                amountTmt: const Value(50000),
                amountUsd: const Value(2500),
                method: const Value('credit'), // Invalid
                expenseDate: Value(now),
                isDeleted: const Value(false),
                createdAt: Value(now),
                updatedAt: Value(now),
                localUpdatedAt: Value(now),
              ),
            ),
        throwsA(anything),
      );
    });

    test('soft-delete flags isDeleted and sets deletedAt', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;
      final now = DateTime.now();

      await db.into(db.expenses).insert(
            ExpensesCompanion(
              id: const Value('exp-1'),
              categoryId: Value(category.id),
              amount: const Value(50000),
              currency: const Value('TMT'),
              rate: const Value(20.0),
              amountTmt: const Value(50000),
              amountUsd: const Value(2500),
              method: const Value('cash'),
              expenseDate: Value(now),
              isDeleted: const Value(false),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );

      final deletedAt = DateTime.now().add(const Duration(hours: 1));
      await (db.update(db.expenses)..where((e) => e.id.equals('exp-1'))).write(
        ExpensesCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(deletedAt),
          updatedAt: Value(deletedAt),
        ),
      );

      final rows = await db.select(db.expenses).get();
      expect(rows.first.isDeleted, true);
      expect(rows.first.deletedAt != null, true);
    });

    test('category custom name and preset key are mutually stored', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Insert a custom category
      await db.into(db.expenseCategories).insert(
            ExpenseCategoriesCompanion(
              id: const Value('cat-custom'),
              presetKey: const Value(null),
              customName: const Value('Custom Expense'),
              iconKey: const Value('icon_custom'),
              sortOrder: const Value(100),
              isArchived: const Value(false),
              createdAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
              localUpdatedAt: Value(DateTime.now()),
            ),
          );

      final rows = await db.select(db.expenseCategories).get();
      final custom = rows.firstWhere((c) => c.id == 'cat-custom');
      expect(custom.presetKey == null, true);
      expect(custom.customName, 'Custom Expense');
    });

    test('indexes are created on expenses table', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // If indexes exist, queries should run (this is a smoke test)
      final categories = await db.select(db.expenseCategories).get();
      final category = categories.first;
      final now = DateTime.now();

      await db.into(db.expenses).insert(
            ExpensesCompanion(
              id: const Value('exp-1'),
              categoryId: Value(category.id),
              amount: const Value(50000),
              currency: const Value('TMT'),
              rate: const Value(20.0),
              amountTmt: const Value(50000),
              amountUsd: const Value(2500),
              method: const Value('cash'),
              expenseDate: Value(now),
              isDeleted: const Value(false),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );

      // Query by category_id (should use idx_expenses_category)
      final byCategory = await (db.select(db.expenses)
            ..where((e) => e.categoryId.equals(category.id)))
          .get();
      expect(byCategory.length, 1);

      // Query by expense_date (should use idx_expenses_date)
      final byDate = await (db.select(db.expenses)
            ..where((e) => e.expenseDate.equals(now)))
          .get();
      expect(byDate.length, 1);
    });
  });
}

QueryExecutor _legacyV2Executor({bool withExpenseTables = false}) {
  return NativeDatabase.memory(
    setup: (db) {
      db
        ..execute('PRAGMA foreign_keys = OFF')
        ..execute('''
CREATE TABLE contacts (
  id TEXT NOT NULL PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT NULL,
  type TEXT NOT NULL,
  note TEXT NULL,
  is_favorite INTEGER NOT NULL DEFAULT 0,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  local_updated_at INTEGER NOT NULL
)
''')
        ..execute('''
CREATE TABLE entries (
  id TEXT NOT NULL PRIMARY KEY,
  contact_id TEXT NOT NULL REFERENCES contacts(id),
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
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  local_updated_at INTEGER NOT NULL
)
''')
        ..execute('''
CREATE TABLE payments (
  id TEXT NOT NULL PRIMARY KEY,
  contact_id TEXT NOT NULL REFERENCES contacts(id),
  payment_direction TEXT NOT NULL,
  amount INTEGER NOT NULL,
  currency TEXT NOT NULL,
  rate REAL NOT NULL,
  amount_tmt INTEGER NOT NULL,
  amount_usd INTEGER NOT NULL,
  method TEXT NOT NULL,
  payment_date INTEGER NOT NULL,
  note TEXT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  local_updated_at INTEGER NOT NULL
)
''')
        ..execute('''
CREATE TABLE payment_allocations (
  id TEXT NOT NULL PRIMARY KEY,
  payment_id TEXT NOT NULL REFERENCES payments(id),
  entry_id TEXT NOT NULL REFERENCES entries(id),
  applied_amount_entry_currency INTEGER NOT NULL,
  applied_amount_tmt INTEGER NOT NULL,
  applied_amount_usd INTEGER NOT NULL,
  applied_rate REAL NOT NULL,
  created_at INTEGER NOT NULL
)
''')
        ..execute('''
CREATE TABLE credit_balances (
  id TEXT NOT NULL PRIMARY KEY,
  contact_id TEXT NOT NULL REFERENCES contacts(id),
  source_payment_id TEXT NOT NULL REFERENCES payments(id),
  currency TEXT NOT NULL,
  rate REAL NOT NULL,
  original_amount INTEGER NOT NULL,
  remaining_amount INTEGER NOT NULL,
  amount_tmt INTEGER NOT NULL,
  amount_usd INTEGER NOT NULL,
  credit_type TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)
''')
        ..execute('''
CREATE TABLE app_settings (
  id INTEGER NOT NULL PRIMARY KEY,
  display_currency TEXT NOT NULL DEFAULT 'TMT',
  default_currency TEXT NOT NULL DEFAULT 'TMT',
  default_rate REAL NOT NULL DEFAULT 20.0,
  pin_enabled INTEGER NOT NULL DEFAULT 0,
  pin_hash TEXT NULL,
  auto_apply_credit_balance INTEGER NOT NULL DEFAULT 0,
  language TEXT NOT NULL DEFAULT 'tk',
  cloud_enabled INTEGER NOT NULL DEFAULT 0
)
''')
        ..execute('''
CREATE TABLE license_state (
  id INTEGER NOT NULL PRIMARY KEY,
  manual_enabled INTEGER NOT NULL DEFAULT 0,
  voice_enabled INTEGER NOT NULL DEFAULT 0,
  expires_at INTEGER NULL,
  last_verified_at INTEGER NULL,
  device_id TEXT NULL,
  token_hash TEXT NULL
)
''');
      if (withExpenseTables) {
        db
          ..execute('''
CREATE TABLE expense_categories (
  id TEXT NOT NULL PRIMARY KEY,
  preset_key TEXT NULL,
  custom_name TEXT NULL,
  icon_key TEXT NOT NULL,
  sort_order INTEGER NOT NULL,
  is_archived INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  local_updated_at INTEGER NOT NULL
)
''')
          ..execute('''
CREATE TABLE expenses (
  id TEXT NOT NULL PRIMARY KEY,
  category_id TEXT NOT NULL REFERENCES expense_categories(id),
  amount INTEGER NOT NULL,
  currency TEXT NOT NULL,
  rate REAL NOT NULL,
  amount_tmt INTEGER NOT NULL,
  amount_usd INTEGER NOT NULL,
  method TEXT NOT NULL DEFAULT 'cash',
  paid_from_cash INTEGER NOT NULL DEFAULT 1,
  expense_date INTEGER NOT NULL,
  note TEXT NULL,
  is_deleted INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER NULL,
  cascade_deleted INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  local_updated_at INTEGER NOT NULL
)
''')
          ..execute(
              'CREATE INDEX idx_expenses_category ON expenses(category_id)')
          ..execute('CREATE INDEX idx_expenses_date ON expenses(expense_date)');
      }
      db.execute('PRAGMA user_version = 2');
    },
  );
}

/// Preset expense categories (matching design spec §4.2)
List<
    ({
      String id,
      String? presetKey,
      String iconKey,
      int sortOrder,
    })> _expensePresets() {
  return [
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
}

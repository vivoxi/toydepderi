import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/expenses/data/expenses_dao.dart';
import 'package:toy_depderi/features/expenses/data/expense_mapper.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

DateTime _dt(int day, int hour) => DateTime.utc(2026, 1, day, hour);

Future<ExpenseCategoriesRow> _getOrCreateCategory(
  AppDatabase db, {
  required String id,
  String? presetKey,
  String? customName,
}) async {
  final existing = await (db.select(db.expenseCategories)
        ..where((c) => c.id.equals(id)))
      .getSingleOrNull();
  if (existing != null) return existing;

  await db.into(db.expenseCategories).insert(
    ExpenseCategoriesCompanion(
      id: Value(id),
      presetKey: Value(presetKey),
      customName: Value(customName),
      iconKey: const Value('test_icon'),
      sortOrder: const Value(1),
      isArchived: const Value(false),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );

  return (db.select(db.expenseCategories)
        ..where((c) => c.id.equals(id)))
      .getSingle();
}

void main() {
  group('ExpensesDaoImpl', () {
    test('upsert creates a new expense', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpensesDaoImpl(db);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-1',
        presetKey: 'rent',
      );

      final now = DateTime.now();
      final expense = expenseRowToExpense(ExpensesRow(
        id: 'exp-1',
        categoryId: category.id,
        amount: 50000,
        currency: 'TMT',
        rate: 20.0,
        amountTmt: 50000,
        amountUsd: 2500,
        method: 'cash',
        expenseDate: now,
        note: 'Rent payment',
        paidFromCash: true,
        isDeleted: false,
        deletedAt: null,
        cascadeDeleted: false,
        createdAt: now,
        updatedAt: now,
        localUpdatedAt: now,
      ));

      await dao.upsert(expense);

      final rows = await db.select(db.expenses).get();
      expect(rows.length, 1);
      expect(rows.first.id, 'exp-1');
      expect(rows.first.note, 'Rent payment');
    });

    test('upsert updates an existing expense', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpensesDaoImpl(db);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-1',
        presetKey: 'rent',
      );

      final now = DateTime.now();

      // Create
      var expense = expenseRowToExpense(ExpensesRow(
        id: 'exp-1',
        categoryId: category.id,
        amount: 50000,
        currency: 'TMT',
        rate: 20.0,
        amountTmt: 50000,
        amountUsd: 2500,
        method: 'cash',
        expenseDate: now,
        note: 'Original',
        paidFromCash: true,
        isDeleted: false,
        deletedAt: null,
        cascadeDeleted: false,
        createdAt: now,
        updatedAt: now,
        localUpdatedAt: now,
      ));

      await dao.upsert(expense);

      // Update
      expense = expense.copyWith(note: 'Updated');
      await dao.upsert(expense);

      final rows = await db.select(db.expenses).get();
      expect(rows.length, 1);
      expect(rows.first.note, 'Updated');
    });

    test('watchAll excludes deleted expenses and sorts by date descending',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpensesDaoImpl(db);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-1',
        presetKey: 'food',
      );

      // Insert non-deleted
      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-1'),
          categoryId: Value(category.id),
          amount: const Value(10000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(10000),
          amountUsd: const Value(500),
          method: const Value('cash'),
          expenseDate: Value(_dt(1, 10)),
          isDeleted: const Value(false),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      // Insert deleted
      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-2'),
          categoryId: Value(category.id),
          amount: const Value(20000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(20000),
          amountUsd: const Value(1000),
          method: const Value('bank'),
          expenseDate: Value(_dt(2, 15)),
          isDeleted: const Value(true),
          deletedAt: Value(DateTime.now()),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      // Insert another non-deleted
      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-3'),
          categoryId: Value(category.id),
          amount: const Value(15000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(15000),
          amountUsd: const Value(750),
          method: const Value('cash'),
          expenseDate: Value(_dt(3, 12)),
          isDeleted: const Value(false),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      final stream = dao.watchAll();
      final expenses = await stream.first;

      // Should only have 2 (deleted excluded)
      expect(expenses.length, 2);

      // Should be sorted by date descending (exp-3 then exp-1)
      expect(expenses[0].id, 'exp-3');
      expect(expenses[1].id, 'exp-1');
    });

    test('watchByDateRange returns expenses within the date range',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpensesDaoImpl(db);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-1',
        presetKey: 'utilities',
      );

      final from = _dt(5, 0);
      final to = _dt(15, 23);

      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-1'),
          categoryId: Value(category.id),
          amount: const Value(10000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(10000),
          amountUsd: const Value(500),
          method: const Value('cash'),
          expenseDate: Value(_dt(4, 10)),
          isDeleted: const Value(false),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-2'),
          categoryId: Value(category.id),
          amount: const Value(15000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(15000),
          amountUsd: const Value(750),
          method: const Value('cash'),
          expenseDate: Value(_dt(10, 10)),
          isDeleted: const Value(false),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-3'),
          categoryId: Value(category.id),
          amount: const Value(20000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(20000),
          amountUsd: const Value(1000),
          method: const Value('bank'),
          expenseDate: Value(_dt(20, 10)),
          isDeleted: const Value(false),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      final expenses = await dao.watchByDateRange(from, to).first;

      expect(expenses.length, 1);
      expect(expenses.first.id, 'exp-2');
    });

    test('watchDeleted returns only deleted expenses', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpensesDaoImpl(db);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-1',
        presetKey: 'rent',
      );

      final now = DateTime.now();

      // Non-deleted
      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-1'),
          categoryId: Value(category.id),
          amount: const Value(10000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(10000),
          amountUsd: const Value(500),
          method: const Value('cash'),
          expenseDate: Value(now),
          isDeleted: const Value(false),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );

      // Deleted
      await db.into(db.expenses).insert(
        ExpensesCompanion(
          id: const Value('exp-2'),
          categoryId: Value(category.id),
          amount: const Value(20000),
          currency: const Value('TMT'),
          rate: const Value(20.0),
          amountTmt: const Value(20000),
          amountUsd: const Value(1000),
          method: const Value('cash'),
          expenseDate: Value(now),
          isDeleted: const Value(true),
          deletedAt: Value(now),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );

      final deleted = await dao.watchDeleted().first;
      expect(deleted.length, 1);
      expect(deleted.first.id, 'exp-2');
    });

    test('dual-currency amounts are correct (TMT and USD)', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpensesDaoImpl(db);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-1',
        presetKey: 'food',
      );

      final now = DateTime.now();
      final expense = expenseRowToExpense(ExpensesRow(
        id: 'exp-1',
        categoryId: category.id,
        amount: 100000, // 1000 USD in cents
        currency: 'USD',
        rate: 20.0, // 1 USD = 20 TMT
        amountTmt: 2000000, // 20000 TMT in cents (100000 * 20)
        amountUsd: 100000, // 1000 USD in cents
        method: 'cash',
        expenseDate: now,
        note: null,
        paidFromCash: true,
        isDeleted: false,
        deletedAt: null,
        cascadeDeleted: false,
        createdAt: now,
        updatedAt: now,
        localUpdatedAt: now,
      ));

      await dao.upsert(expense);

      final rows = await db.select(db.expenses).get();
      expect(rows.first.amount, 100000);
      expect(rows.first.currency, 'USD');
      expect(rows.first.rate, 20.0);
      expect(rows.first.amountTmt, 2000000);
      expect(rows.first.amountUsd, 100000);
    });
  });

  group('ExpenseCategoriesDaoImpl', () {
    test('watchAll returns non-archived categories', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpenseCategoriesDaoImpl(db);

      // Archived category should not appear
      await db.into(db.expenseCategories).insert(
        ExpenseCategoriesCompanion(
          id: const Value('cat-archived'),
          presetKey: const Value(null),
          customName: const Value('Archived'),
          iconKey: const Value('icon'),
          sortOrder: const Value(100),
          isArchived: const Value(true),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          localUpdatedAt: Value(DateTime.now()),
        ),
      );

      final categories = await dao.watchAll().first;
      // Should include the 6 presets and exclude the archived one
      expect(categories.length, 6);
      expect(
        categories.every((c) => !c.isArchived),
        true,
      );
    });

    test('upsert creates a new custom category', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = ExpenseCategoriesDaoImpl(db);

      final now = DateTime.now();
      final category = ExpenseCategory(
        id: 'cat-custom',
        presetKey: null,
        customName: 'My Custom Category',
        iconKey: 'custom_icon',
        sortOrder: 100,
        isArchived: false,
        createdAt: now,
        updatedAt: now,
        localUpdatedAt: now,
      );

      await dao.upsert(category);

      final rows = await db.select(db.expenseCategories).get();
      final custom = rows.firstWhere((c) => c.id == 'cat-custom');
      expect(custom.customName, 'My Custom Category');
      expect(custom.presetKey, isNull);
    });
  });
}

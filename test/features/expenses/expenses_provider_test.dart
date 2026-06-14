import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/expenses/data/expenses_dao.dart';

// ── Test helpers ──────────────────────────────────────────────────────────────

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

DateTime _dt(int day, int hour, int minute) =>
    DateTime.utc(2026, 1, day, hour, minute);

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

Future<void> _insertExpense(
  AppDatabase db, {
  required String id,
  required String categoryId,
  required int amountTmt,
  required int amountUsd,
  required DateTime date,
  bool isDeleted = false,
}) async {
  await db.into(db.expenses).insert(
    ExpensesCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      amount: Value(amountTmt),
      currency: const Value('TMT'),
      rate: const Value(20.0),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      method: const Value('cash'),
      expenseDate: Value(date),
      note: const Value('Test expense'),
      paidFromCash: const Value(true),
      isDeleted: Value(isDeleted),
      deletedAt: Value(isDeleted ? DateTime.now() : null),
      cascadeDeleted: const Value(false),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );
}

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  group('expensesDaoProvider integration', () {
    test('1 — watchByDateRange returns current month expenses only', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-food',
        presetKey: 'food',
      );

      // Insert 3 expenses in Jan 2026
      await _insertExpense(
        db,
        id: 'exp-1',
        categoryId: category.id,
        amountTmt: 100,
        amountUsd: 5,
        date: _dt(5, 10, 0),
      );
      await _insertExpense(
        db,
        id: 'exp-2',
        categoryId: category.id,
        amountTmt: 200,
        amountUsd: 10,
        date: _dt(15, 14, 0),
      );
      await _insertExpense(
        db,
        id: 'exp-3',
        categoryId: category.id,
        amountTmt: 150,
        amountUsd: 7,
        date: _dt(25, 18, 0),
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      expect(expenses.length, 3);
      expect(expenses.every((e) => !e.isDeleted), true);
    });

    test('2 — date-range boundary: includes at start, excludes before', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-test',
        presetKey: 'test',
      );

      // Exactly at start of Jan 2026 (00:00:00)
      await _insertExpense(
        db,
        id: 'exp-at-start',
        categoryId: category.id,
        amountTmt: 100,
        amountUsd: 5,
        date: DateTime.utc(2026, 1, 1, 0, 0, 0),
      );

      // Instant before start (Dec 31, 23:59:59)
      await _insertExpense(
        db,
        id: 'exp-before-start',
        categoryId: category.id,
        amountTmt: 200,
        amountUsd: 10,
        date: DateTime.utc(2025, 12, 31, 23, 59, 59),
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      expect(expenses.length, 1);
      expect(expenses.first.id, 'exp-at-start');
    });

    test('3 — soft-deleted expenses are excluded from results', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-del',
        presetKey: 'delete-test',
      );

      // Active expense
      await _insertExpense(
        db,
        id: 'exp-active',
        categoryId: category.id,
        amountTmt: 100,
        amountUsd: 5,
        date: _dt(10, 10, 0),
        isDeleted: false,
      );

      // Soft-deleted expense
      await _insertExpense(
        db,
        id: 'exp-deleted',
        categoryId: category.id,
        amountTmt: 200,
        amountUsd: 10,
        date: _dt(20, 14, 0),
        isDeleted: true,
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      expect(expenses.length, 1);
      expect(expenses.first.isDeleted, false);
    });

    test('4 — watch stream emits on data change', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final category = await _getOrCreateCategory(
        db,
        id: 'cat-stream',
        presetKey: 'stream-test',
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final streamFuture = dao.watchByDateRange(startOfMonth, endOfMonth).take(2).toList();

      // Give stream time to emit first empty state
      await Future.delayed(const Duration(milliseconds: 50));

      // Insert an expense
      await _insertExpense(
        db,
        id: 'exp-stream',
        categoryId: category.id,
        amountTmt: 500,
        amountUsd: 25,
        date: _dt(12, 12, 0),
      );

      final results = await streamFuture;
      expect(results.length, 2);
      expect(results[0], isEmpty); // Initial empty
      expect(results[1].length, 1); // After insert
    });

    test('5 — category breakdown computed correctly from expenses', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final catFood = await _getOrCreateCategory(
        db,
        id: 'cat-food',
        presetKey: 'food',
      );
      final catTransport = await _getOrCreateCategory(
        db,
        id: 'cat-transport',
        presetKey: 'transport',
      );

      // Food: 300 (100 + 200)
      await _insertExpense(
        db,
        id: 'exp-food-1',
        categoryId: catFood.id,
        amountTmt: 100,
        amountUsd: 5,
        date: _dt(5, 10, 0),
      );
      await _insertExpense(
        db,
        id: 'exp-food-2',
        categoryId: catFood.id,
        amountTmt: 200,
        amountUsd: 10,
        date: _dt(10, 14, 0),
      );

      // Transport: 150
      await _insertExpense(
        db,
        id: 'exp-transport-1',
        categoryId: catTransport.id,
        amountTmt: 150,
        amountUsd: 7,
        date: _dt(15, 18, 0),
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      // Verify food category has highest amount
      final foodExpenses = expenses.where((e) => e.categoryId == catFood.id);
      final transportExpenses = expenses.where((e) => e.categoryId == catTransport.id);

      final foodTotal =
          foodExpenses.fold(0, (sum, e) => sum + e.amountTmt);
      final transportTotal =
          transportExpenses.fold(0, (sum, e) => sum + e.amountTmt);

      expect(foodTotal, 300);
      expect(transportTotal, 150);
      expect(foodTotal > transportTotal, true);
    });

    test('6 — shares sum to 100 percent', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final catA = await _getOrCreateCategory(
        db,
        id: 'cat-a',
        customName: 'Category A',
      );
      final catB = await _getOrCreateCategory(
        db,
        id: 'cat-b',
        customName: 'Category B',
      );

      // 1000 + 1000 + 1000 = 3000 total
      await _insertExpense(
        db,
        id: 'exp-a-1',
        categoryId: catA.id,
        amountTmt: 1000,
        amountUsd: 50,
        date: _dt(5, 10, 0),
      );
      await _insertExpense(
        db,
        id: 'exp-b-1',
        categoryId: catB.id,
        amountTmt: 1000,
        amountUsd: 50,
        date: _dt(10, 14, 0),
      );
      await _insertExpense(
        db,
        id: 'exp-a-2',
        categoryId: catA.id,
        amountTmt: 1000,
        amountUsd: 50,
        date: _dt(15, 18, 0),
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      final aTotal =
          expenses.where((e) => e.categoryId == catA.id).fold(0, (sum, e) => sum + e.amountTmt);
      final bTotal =
          expenses.where((e) => e.categoryId == catB.id).fold(0, (sum, e) => sum + e.amountTmt);

      final grandTotal = aTotal + bTotal;
      final aPercent = (aTotal / grandTotal) * 100;
      final bPercent = (bTotal / grandTotal) * 100;
      final totalPercent = aPercent + bPercent;

      expect(totalPercent, closeTo(100.0, 0.01));
    });

    test('7 — empty result when no expenses in period', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      expect(expenses, isEmpty);
    });

    test('8 — soft-deleted excluded from breakdown computation', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final catFood = await _getOrCreateCategory(
        db,
        id: 'cat-food',
        presetKey: 'food',
      );
      final catRent = await _getOrCreateCategory(
        db,
        id: 'cat-rent',
        presetKey: 'rent',
      );

      // Active food: 100
      await _insertExpense(
        db,
        id: 'exp-food',
        categoryId: catFood.id,
        amountTmt: 100,
        amountUsd: 5,
        date: _dt(5, 10, 0),
        isDeleted: false,
      );

      // Deleted rent: 200 (should not count)
      await _insertExpense(
        db,
        id: 'exp-rent-deleted',
        categoryId: catRent.id,
        amountTmt: 200,
        amountUsd: 10,
        date: _dt(15, 18, 0),
        isDeleted: true,
      );

      final dao = ExpensesDaoImpl(db);
      final startOfMonth = DateTime.utc(2026, 1, 1);
      final endOfMonth = DateTime.utc(2026, 1, 31, 23, 59, 59);

      final expenses = await dao.watchByDateRange(startOfMonth, endOfMonth).first;

      // Only food should be in results
      expect(expenses.length, 1);
      expect(expenses.first.categoryId, catFood.id);
      expect(expenses.first.amountTmt, 100);
    });
  });
}

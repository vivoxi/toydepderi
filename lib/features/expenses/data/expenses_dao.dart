import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/expenses/data/expense_mapper.dart';
import 'package:toy_depderi/features/expenses/data/expenses_repository.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/data/category_mapper.dart';
import 'package:toy_depderi/features/expenses/data/categories_repository.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';

part 'expenses_dao.g.dart';

@DriftAccessor(tables: [Expenses, ExpenseCategories])
class ExpensesDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$ExpensesDaoImplMixin
    implements ExpensesRepository {
  ExpensesDaoImpl(super.db);

  @override
  Stream<List<Expense>> watchAll() {
    return (select(expenses)
          ..where((e) => e.isDeleted.equals(false))
          ..orderBy([
            (e) =>
                OrderingTerm(expression: e.expenseDate, mode: OrderingMode.desc)
          ]))
        .watch()
        .map((rows) => rows.map(expenseRowToExpense).toList());
  }

  @override
  Stream<List<Expense>> watchByDateRange(DateTime from, DateTime to) {
    return (select(expenses)
          ..where((e) =>
              e.isDeleted.equals(false) &
              e.expenseDate.isBetweenValues(from, to))
          ..orderBy([
            (e) =>
                OrderingTerm(expression: e.expenseDate, mode: OrderingMode.desc)
          ]))
        .watch()
        .map((rows) => rows.map(expenseRowToExpense).toList());
  }

  @override
  Stream<List<Expense>> watchDeleted() {
    return (select(expenses)..where((e) => e.isDeleted.equals(true)))
        .watch()
        .map((rows) => rows.map(expenseRowToExpense).toList());
  }

  @override
  Future<void> upsert(Expense expense) async {
    await into(expenses).insertOnConflictUpdate(expenseToCompanion(expense));
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now();
    await (update(expenses)..where((e) => e.id.equals(id))).write(
      ExpensesCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> restore(String id) async {
    final now = DateTime.now();
    await (update(expenses)..where((e) => e.id.equals(id))).write(
      ExpensesCompanion(
        isDeleted: const Value(false),
        deletedAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> permanentDelete(String id) async {
    await (delete(expenses)..where((e) => e.id.equals(id))).go();
  }
}

@DriftAccessor(tables: [ExpenseCategories])
class ExpenseCategoriesDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$ExpenseCategoriesDaoImplMixin
    implements CategoriesRepository {
  ExpenseCategoriesDaoImpl(super.db);

  static const _defaultPresets = [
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
    // NOTE: 'wages' and 'goods' were removed as presets — buying goods on
    // credit / owing wages is a payable (bergi), tracked as a ledger entry on
    // a contact, not a counterparty-less cash expense. Existing users keep
    // their seeded cat-goods/cat-wages rows (grandfathered); new installs no
    // longer get them, and the parser redirects those guesses to 'other'.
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

  @override
  Stream<List<ExpenseCategory>> watchAll() {
    return (select(expenseCategories)
          ..where((c) => c.isArchived.equals(false))
          ..orderBy([
            (c) => OrderingTerm(expression: c.sortOrder, mode: OrderingMode.asc)
          ]))
        .watch()
        .map((rows) => rows.map(expenseCategoryRowToExpenseCategory).toList());
  }

  @override
  Future<void> upsert(ExpenseCategory category) async {
    await into(expenseCategories)
        .insertOnConflictUpdate(expenseCategoryToCompanion(category));
  }

  @override
  Future<void> ensureDefaultCategories() async {
    final now = DateTime.now();
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        expenseCategories,
        [
          for (final preset in _defaultPresets)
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
        ],
      );
    });
  }
}

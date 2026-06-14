import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A budget category with its actual spend (Σ of its expenses).
class CategoryWithSpend {
  final BudgetCategoryRow category;
  final int spent;
  const CategoryWithSpend({required this.category, required this.spent});
}

/// Reads/writes budget categories and expenses.
///
/// Note: sums treat amounts as one currency (TMT). Mixed TMT/USD totals are not
/// converted (no rate engine); USD expenses are an edge case for v1.
class BudgetDao {
  final AppDatabase _db;
  BudgetDao(this._db);

  Stream<List<CategoryWithSpend>> watchCategories(String toyId) {
    final spent = _db.expenses.amount.sum();
    final query = _db.select(_db.budgetCategories).join([
      leftOuterJoin(
        _db.expenses,
        _db.expenses.categoryId.equalsExp(_db.budgetCategories.id) &
            _db.expenses.isDeleted.equals(false),
      ),
    ])
      ..where(_db.budgetCategories.toyId.equals(toyId) &
          _db.budgetCategories.isArchived.equals(false))
      ..addColumns([spent])
      ..groupBy([_db.budgetCategories.id])
      ..orderBy([
        OrderingTerm(expression: _db.budgetCategories.sortOrder),
      ]);

    return query.watch().map((rows) => [
          for (final r in rows)
            CategoryWithSpend(
              category: r.readTable(_db.budgetCategories),
              spent: r.read(spent) ?? 0,
            ),
        ]);
  }

  Future<void> addExpense({
    required String categoryId,
    required int amount,
    String currency = 'TMT',
    String? eventId,
    String? payee,
    required DateTime date,
    String? note,
  }) async {
    final now = DateTime.now();
    await _db.into(_db.expenses).insert(ExpensesCompanion.insert(
          id: _uuid.v4(),
          categoryId: categoryId,
          amount: amount,
          spentDate: date,
          createdAt: now,
          updatedAt: now,
          currency: Value(currency),
          eventId: Value(eventId),
          payee: Value(payee),
          note: Value(note),
        ));
  }

  Future<void> setPlanned(String categoryId, int plannedAmount) async {
    await (_db.update(_db.budgetCategories)
          ..where((c) => c.id.equals(categoryId)))
        .write(BudgetCategoriesCompanion(
      plannedAmount: Value(plannedAmount),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<String> addCategory({
    required String toyId,
    required String name,
    int sortOrder = 100,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.budgetCategories).insert(BudgetCategoriesCompanion.insert(
          id: id,
          toyId: toyId,
          name: name,
          sortOrder: Value(sortOrder),
          createdAt: now,
          updatedAt: now,
        ));
    return id;
  }
}

import 'package:toy_depderi/features/expenses/domain/expense_category.dart';

abstract class CategoriesRepository {
  Stream<List<ExpenseCategory>> watchAll();
  Future<void> upsert(ExpenseCategory category);
  Future<void> ensureDefaultCategories();
}

import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';

ExpenseCategory expenseCategoryRowToExpenseCategory(
  ExpenseCategoriesRow row,
) {
  return ExpenseCategory(
    id: row.id,
    presetKey: row.presetKey,
    customName: row.customName,
    iconKey: row.iconKey,
    sortOrder: row.sortOrder,
    isArchived: row.isArchived,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    localUpdatedAt: row.localUpdatedAt,
  );
}

ExpenseCategoriesCompanion expenseCategoryToCompanion(
  ExpenseCategory category,
) {
  return ExpenseCategoriesCompanion(
    id: Value(category.id),
    presetKey: Value(category.presetKey),
    customName: Value(category.customName),
    iconKey: Value(category.iconKey),
    sortOrder: Value(category.sortOrder),
    isArchived: Value(category.isArchived),
    createdAt: Value(category.createdAt),
    updatedAt: Value(category.updatedAt),
    localUpdatedAt: Value(category.localUpdatedAt),
  );
}

import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';

Expense expenseRowToExpense(ExpensesRow row) {
  return Expense(
    id: row.id,
    categoryId: row.categoryId,
    amount: row.amount,
    currency: row.currency,
    rate: row.rate,
    amountTmt: row.amountTmt,
    amountUsd: row.amountUsd,
    method: row.method,
    expenseDate: row.expenseDate,
    note: row.note,
    paidFromCash: row.paidFromCash,
    isDeleted: row.isDeleted,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

ExpensesCompanion expenseToCompanion(Expense expense) {
  return ExpensesCompanion(
    id: Value(expense.id),
    categoryId: Value(expense.categoryId),
    amount: Value(expense.amount),
    currency: Value(expense.currency),
    rate: Value(expense.rate),
    amountTmt: Value(expense.amountTmt),
    amountUsd: Value(expense.amountUsd),
    method: Value(expense.method),
    expenseDate: Value(expense.expenseDate),
    note: Value(expense.note),
    paidFromCash: Value(expense.paidFromCash),
    isDeleted: Value(expense.isDeleted),
    createdAt: Value(expense.createdAt),
    updatedAt: Value(expense.updatedAt),
    localUpdatedAt: Value(DateTime.now()),
  );
}

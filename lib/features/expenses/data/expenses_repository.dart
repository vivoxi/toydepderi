import 'package:toy_depderi/features/expenses/domain/expense.dart';

abstract class ExpensesRepository {
  Stream<List<Expense>> watchAll();
  Stream<List<Expense>> watchByDateRange(DateTime from, DateTime to);
  Stream<List<Expense>> watchDeleted();
  Future<void> upsert(Expense expense);
  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<void> permanentDelete(String id);
}

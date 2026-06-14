import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/budget/data/budget_dao.dart';
import 'package:toy_depderi/features/budget/data/loan_dao.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

final budgetDaoProvider = Provider<BudgetDao>((ref) {
  return BudgetDao(ref.watch(appDatabaseProvider));
});

final loanDaoProvider = Provider<LoanDao>((ref) {
  return LoanDao(ref.watch(appDatabaseProvider));
});

final budgetCategoriesProvider =
    StreamProvider<List<CategoryWithSpend>>((ref) {
  final toy = ref.watch(activeToyProvider).valueOrNull;
  if (toy == null) return Stream.value(const []);
  return ref.watch(budgetDaoProvider).watchCategories(toy.id);
});

/// Whole-toý planned vs spent, derived from the category list.
final budgetTotalsProvider = Provider<({int planned, int spent})>((ref) {
  final cats = ref.watch(budgetCategoriesProvider).valueOrNull ?? const [];
  var planned = 0;
  var spent = 0;
  for (final c in cats) {
    planned += c.category.plannedAmount;
    spent += c.spent;
  }
  return (planned: planned, spent: spent);
});

final loansProvider = StreamProvider<List<LoanWithBalance>>((ref) {
  final toy = ref.watch(activeToyProvider).valueOrNull;
  if (toy == null) return Stream.value(const []);
  return ref.watch(loanDaoProvider).watchLoans(toy.id);
});

/// Total still owed across all loans.
final loanOutstandingProvider = Provider<int>((ref) {
  final loans = ref.watch(loansProvider).valueOrNull ?? const [];
  return loans.fold<int>(0, (sum, l) => sum + (l.balance > 0 ? l.balance : 0));
});

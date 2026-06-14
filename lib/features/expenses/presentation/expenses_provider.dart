import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_categories_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

/// Period filter for the expenses list.
enum ExpensePeriodFilter {
  thisWeek,
  thisMonth,
  customRange,
}

/// Providers for period filter state.
final expensePeriodFilterProvider =
    StateProvider<ExpensePeriodFilter>((ref) => ExpensePeriodFilter.thisMonth);

final expensePeriodStartDateProvider = StateProvider<DateTime?>((ref) => null);
final expensePeriodEndDateProvider = StateProvider<DateTime?>((ref) => null);

/// Get the date range (from, to) based on the selected period filter.
final expenseDateRangeProvider =
    Provider.family<(DateTime, DateTime), ExpensePeriodFilter>((ref, filter) {
  final now = DateTime.now();

  switch (filter) {
    case ExpensePeriodFilter.thisWeek:
      // Start of week: Monday
      final daysFromMonday = now.weekday - 1;
      final weekStart = now.subtract(Duration(days: daysFromMonday));
      return (
        DateTime(weekStart.year, weekStart.month, weekStart.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
    case ExpensePeriodFilter.thisMonth:
      return (
        DateTime(now.year, now.month, 1),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
    case ExpensePeriodFilter.customRange:
      final start = ref.watch(expensePeriodStartDateProvider);
      final end = ref.watch(expensePeriodEndDateProvider);

      if (start == null || end == null) {
        // Default to this month if custom range not set
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
      }

      return (
        DateTime(start.year, start.month, start.day),
        DateTime(end.year, end.month, end.day, 23, 59, 59),
      );
  }
});

/// All non-deleted expenses for the selected period.
final expensesByPeriodProvider =
    StreamProvider.autoDispose<List<Expense>>((ref) {
  final filter = ref.watch(expensePeriodFilterProvider);
  final (from, to) = ref.watch(expenseDateRangeProvider(filter));
  return ref.watch(expensesDaoProvider).watchByDateRange(from, to);
});

/// Total expense amount in the display currency for the period.
///
/// Derived synchronously from [expensesByPeriodProvider] so it never spins up
/// a second stream: a derived `StreamProvider` would tear down and recreate its
/// stream on every upstream emission, re-entering `AsyncLoading` each time and
/// making the total flash `0` (visible flicker). `whenData` instead forwards
/// the upstream loading/error states untouched and only maps the data.
final totalExpenseProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final expensesAsync = ref.watch(expensesByPeriodProvider);
  final settings = ref.watch(settingsProvider);

  return expensesAsync.whenData((expenses) {
    int total = 0;
    for (final expense in expenses) {
      if (!expense.isDeleted) {
        final amount = settings.displayCurrency == 'USD'
            ? expense.amountUsd
            : expense.amountTmt;
        total = total + amount;
      }
    }
    return total;
  });
});

/// Category breakdown: list of (categoryId, categoryName, summed amount, share %).
class CategoryBreakdown {
  final String categoryId;
  final String categoryName;
  final int amount;
  final double sharePercent;

  CategoryBreakdown({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.sharePercent,
  });
}

/// Category breakdown for the period (sorted by amount descending).
///
/// Like [totalExpenseProvider], this is derived synchronously to avoid the
/// loading flash a recreated stream would cause. Category display names use
/// whatever [allExpenseCategoriesProvider] has loaded so far (they are stable
/// presets); the provider re-derives automatically when categories arrive.
final categoryBreakdownProvider =
    Provider.autoDispose<AsyncValue<List<CategoryBreakdown>>>((ref) {
  final expensesAsync = ref.watch(expensesByPeriodProvider);
  final settings = ref.watch(settingsProvider);
  final categories = ref.watch(allExpenseCategoriesProvider).valueOrNull ??
      const <ExpenseCategory>[];
  final categoryMap = {for (final cat in categories) cat.id: cat};

  return expensesAsync.whenData((expenses) {
    // Sum by category in the display currency.
    final Map<String, int> categoryTotals = {};
    for (final expense in expenses) {
      if (!expense.isDeleted) {
        final amount = settings.displayCurrency == 'USD'
            ? expense.amountUsd
            : expense.amountTmt;
        categoryTotals[expense.categoryId] =
            (categoryTotals[expense.categoryId] ?? 0) + amount;
      }
    }

    if (categoryTotals.isEmpty) {
      return <CategoryBreakdown>[];
    }

    // Build breakdown with share %.
    final total = categoryTotals.values.fold<int>(0, (a, b) => a + b);
    final breakdown = categoryTotals.entries.map((entry) {
      final category = categoryMap[entry.key];
      final sharePercent =
          total > 0 ? (entry.value.toDouble() / total.toDouble()) * 100 : 0.0;
      return CategoryBreakdown(
        categoryId: entry.key,
        categoryName: category?.getDisplayName() ?? 'Unknown',
        amount: entry.value,
        sharePercent: sharePercent,
      );
    }).toList();

    // Sort by amount descending.
    breakdown.sort((a, b) => b.amount.compareTo(a.amount));
    return breakdown;
  });
});

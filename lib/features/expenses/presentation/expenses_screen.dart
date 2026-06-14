import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/amount_display_widget.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/expenses/presentation/expenses_provider.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  final String? categoryId;

  const ExpensesScreen({super.key, this.categoryId});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final filter = ref.watch(expensePeriodFilterProvider);
    final expenses = ref.watch(expensesByPeriodProvider);
    final totalExpense = ref.watch(totalExpenseProvider);
    final categoryBreakdown = ref.watch(categoryBreakdownProvider);
    final settings = ref.watch(settingsProvider);

    // If viewing a specific category, filter expenses
    final filteredExpenses = expenses.whenData((list) {
      if (widget.categoryId != null) {
        return list.where((e) => e.categoryId == widget.categoryId).toList();
      }
      return list;
    });

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(
        title: Text(
          widget.categoryId != null ? l.expensesByCategory : l.expensesTitle,
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Period filter (only show if not viewing a specific category)
            if (widget.categoryId == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: HspSegmented<ExpensePeriodFilter>(
                  value: filter,
                  options: [
                    (ExpensePeriodFilter.thisWeek, l.thisWeek),
                    (ExpensePeriodFilter.thisMonth, l.thisMonth),
                    (ExpensePeriodFilter.customRange, l.customRange),
                  ],
                  onChanged: (v) =>
                      ref.read(expensePeriodFilterProvider.notifier).state = v,
                ),
              ),

            // Total expense card
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: totalExpense.when(
                data: (total) => _TotalExpenseCard(
                  amount: total,
                  displayCurrency: settings.displayCurrency,
                ),
                loading: () => const _TotalExpenseCard(
                  amount: 0,
                  displayCurrency: 'TMT',
                ),
                error: (e, st) => const _TotalExpenseCard(
                  amount: 0,
                  displayCurrency: 'TMT',
                ),
              ),
            ),

            // Category breakdown (only if not viewing a specific category)
            if (widget.categoryId == null)
              categoryBreakdown.when(
                data: (breakdown) {
                  if (breakdown.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _CategoryBreakdownCard(
                      breakdown: breakdown,
                      displayCurrency: settings.displayCurrency,
                      onCategoryTap: (categoryId) {
                        // Navigate to view expenses for this category
                        context.push('/app/expenses?categoryId=$categoryId');
                      },
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: CircularProgressIndicator(),
                ),
                error: (e, st) => const SizedBox.shrink(),
              ),

            // Expenses list
            Expanded(
              child: filteredExpenses.when(
                data: (expenses) {
                  if (expenses.isEmpty) {
                    return EmptyStateWidget(message: l.emptyExpenses);
                  }

                  // Sort by date descending
                  final sorted = List.from(expenses)
                    ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: sorted.length,
                    itemBuilder: (context, index) {
                      final expense = sorted[index];
                      return _ExpenseListItem(
                        expense: expense,
                        displayCurrency: settings.displayCurrency,
                        onTap: () {
                          context.push('/app/expenses/${expense.id}/edit');
                        },
                      );
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(
                  child: Text(l.errorLoadingData),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => guardedAdd(
          context,
          ref,
          canAdd: ref.watch(canAddExpenseProvider),
          route: '/app/expenses/new',
          reason: AppLocalizations.of(context)!.upgradeFreeLimitReached,
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _TotalExpenseCard extends StatelessWidget {
  final int amount;
  final String displayCurrency;

  const _TotalExpenseCard({
    required this.amount,
    required this.displayCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.totalOut,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          AmountDisplayWidget(
            amount: amount,
            currency: displayCurrency,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  final List<CategoryBreakdown> breakdown;
  final String displayCurrency;
  final Function(String) onCategoryTap;

  const _CategoryBreakdownCard({
    required this.breakdown,
    required this.displayCurrency,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.expensesByCategory,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          ...breakdown.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => onCategoryTap(item.categoryId),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizeDisplayName(item.categoryName, l),
                              style: AppTextStyles.body,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.sharePercent.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.text2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AmountDisplayWidget(
                        amount: item.amount,
                        currency: displayCurrency,
                        style: AppTextStyles.bodyStrong,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }


}

class _ExpenseListItem extends StatelessWidget {
  final Expense expense;
  final String displayCurrency;
  final VoidCallback onTap;

  const _ExpenseListItem({
    required this.expense,
    required this.displayCurrency,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final dateFmt = DateFormat('dd.MM.yyyy');
    final amount = displayCurrency == 'USD' ? expense.amountUsd : expense.amountTmt;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                dateFmt.format(expense.expenseDate),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.note ?? l.expensesTitle,
                    style: AppTextStyles.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    expense.method == 'cash' ? l.expenseMethodCash : l.expenseMethodBank,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.text2,
                    ),
                  ),
                ],
              ),
            ),
            AmountDisplayWidget(
              amount: amount,
              currency: displayCurrency,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/features/budget/data/budget_dao.dart';
import 'package:toy_depderi/features/budget/data/loan_dao.dart';
import 'package:toy_depderi/features/budget/presentation/add_expense_sheet.dart';
import 'package:toy_depderi/features/budget/presentation/add_loan_sheet.dart';
import 'package:toy_depderi/features/budget/presentation/budget_providers.dart';

/// Býujet — plan vs spend per category, plus toý-financing loans.
class ByujetScreen extends ConsumerWidget {
  const ByujetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(budgetCategoriesProvider).valueOrNull ?? const [];
    final totals = ref.watch(budgetTotalsProvider);
    final loans = ref.watch(loansProvider).valueOrNull ?? const [];
    final outstanding = ref.watch(loanOutstandingProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addLoan(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Karz goş', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const Text('Býujet', style: AppTextStyles.title),
            const SizedBox(height: 12),
            _TotalsCard(planned: totals.planned, spent: totals.spent),
            const SizedBox(height: 20),
            const Text('Çykdajy maddalary',
                style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            if (cats.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('Maddalar ýok.',
                      style: TextStyle(color: AppColors.text3)),
                ),
              )
            else
              for (final c in cats) ...[
                _CategoryRow(
                  data: c,
                  onAddExpense: () => _addExpense(context, c),
                  onEditPlanned: () => _editPlanned(context, ref, c),
                ),
                const SizedBox(height: 6),
              ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Karzlar', style: AppTextStyles.sectionTitle),
                if (outstanding > 0)
                  Text('Galyndy: ${formatMoney(outstanding)}',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.negativeOn)),
              ],
            ),
            const SizedBox(height: 8),
            if (loans.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('Karz ýok.',
                      style: TextStyle(color: AppColors.text3)),
                ),
              )
            else
              for (final l in loans) ...[
                _LoanRow(
                  data: l,
                  onAddPayment: () => _addPayment(context, ref, l),
                ),
                const SizedBox(height: 6),
              ],
          ],
        ),
      ),
    );
  }

  void _addExpense(BuildContext context, CategoryWithSpend c) {
    _showSheet(
      context,
      AddExpenseSheet(categoryId: c.category.id, categoryName: c.category.name),
    );
  }

  void _addLoan(BuildContext context) {
    _showSheet(context, const AddLoanSheet());
  }

  void _showSheet(BuildContext context, Widget child) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => child,
    );
  }

  Future<void> _editPlanned(
      BuildContext context, WidgetRef ref, CategoryWithSpend c) async {
    final ctrl = TextEditingController(
        text: c.category.plannedAmount > 0
            ? centsToInputText(c.category.plannedAmount)
            : '');
    final cents = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c.category.name),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Meýilleşdirilen (manat)',
              border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Goýbolsun'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, tryParseMoneyToCents(ctrl.text) ?? 0),
            child: const Text('Ýatda sakla'),
          ),
        ],
      ),
    );
    if (cents != null) {
      await ref.read(budgetDaoProvider).setPlanned(c.category.id, cents);
    }
  }

  Future<void> _addPayment(
      BuildContext context, WidgetRef ref, LoanWithBalance l) async {
    final ctrl = TextEditingController();
    final cents = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${l.personName} · töleg'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Galyndy: ${formatMoney(l.balance, l.loan.currency)}',
                style: AppTextStyles.caption),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Töleg mukdary', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Goýbolsun'),
          ),
          FilledButton(
            onPressed: () {
              final v = tryParseMoneyToCents(ctrl.text);
              if (v != null && v > 0) Navigator.pop(ctx, v);
            },
            child: const Text('Goş'),
          ),
        ],
      ),
    );
    if (cents != null) {
      await ref
          .read(loanDaoProvider)
          .addPayment(loanId: l.loan.id, amount: cents, date: DateTime.now());
    }
  }
}

class _TotalsCard extends StatelessWidget {
  final int planned;
  final int spent;
  const _TotalsCard({required this.planned, required this.spent});

  @override
  Widget build(BuildContext context) {
    final ratio = planned > 0 ? (spent / planned).clamp(0.0, 1.0) : 0.0;
    final over = planned > 0 && spent > planned;
    final remaining = planned - spent;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkGradientStart, AppColors.darkGradientEnd],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sarp edilen',
              style: TextStyle(color: AppColors.onDark2, fontSize: 13)),
          const SizedBox(height: 4),
          Text(formatMoney(spent),
              style: AppTextStyles.amountHero.copyWith(color: AppColors.onDark)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.onDarkTint,
              valueColor: AlwaysStoppedAnimation(
                  over ? AppColors.onDarkNeg : AppColors.onDarkPos),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Meýilnama: ${formatMoney(planned)}',
                  style: const TextStyle(
                      color: AppColors.onDark2, fontSize: 12.5)),
              Text(
                over
                    ? 'Aşa: ${formatMoney(-remaining)}'
                    : 'Galyndy: ${formatMoney(remaining)}',
                style: TextStyle(
                    color: over ? AppColors.onDarkNeg : AppColors.onDarkPos,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final CategoryWithSpend data;
  final VoidCallback onAddExpense;
  final VoidCallback onEditPlanned;
  const _CategoryRow({
    required this.data,
    required this.onAddExpense,
    required this.onEditPlanned,
  });

  @override
  Widget build(BuildContext context) {
    final planned = data.category.plannedAmount;
    final spent = data.spent;
    final ratio = planned > 0 ? (spent / planned).clamp(0.0, 1.0) : 0.0;
    final over = planned > 0 && spent > planned;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onAddExpense,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(data.category.name,
                      style: AppTextStyles.bodyStrong),
                ),
                Text(formatMoney(spent),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: over ? AppColors.negativeOn : AppColors.text)),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onEditPlanned,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      planned > 0 ? '/ ${formatMoney(planned)}' : '/ goý',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.primaryDeep),
                    ),
                  ),
                ),
              ],
            ),
            if (planned > 0) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceSoft,
                  valueColor: AlwaysStoppedAnimation(
                      over ? AppColors.negative : AppColors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoanRow extends StatelessWidget {
  final LoanWithBalance data;
  final VoidCallback onAddPayment;
  const _LoanRow({required this.data, required this.onAddPayment});

  @override
  Widget build(BuildContext context) {
    final settled = data.isSettled;
    final due = data.loan.dueDate;
    final sub = [
      'Alnan: ${DateFormat('d MMM yyyy').format(data.loan.dateTaken)}',
      if (due != null) 'gaýtarmaly: ${DateFormat('d MMM').format(due)}',
    ].join(' · ');

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: settled ? null : onAddPayment,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.personName, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(sub, style: AppTextStyles.caption),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  settled
                      ? 'Tölendi'
                      : formatMoney(data.balance, data.loan.currency),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: settled ? AppColors.primaryDeep : AppColors.negativeOn,
                  ),
                ),
                Text(formatMoney(data.loan.amount, data.loan.currency),
                    style: AppTextStyles.caption.copyWith(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

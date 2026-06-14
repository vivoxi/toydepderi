import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/amount_display_widget.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payment_method_chip.dart';
import 'package:toy_depderi/features/transactions/presentation/transactions_provider.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_categories_provider.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class TransactionsView extends ConsumerStatefulWidget {
  const TransactionsView({super.key});

  @override
  ConsumerState<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends ConsumerState<TransactionsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final items = ref.watch(transactionFeedProvider);
    final displayCurrency = ref.watch(currentTransactionCurrencyProvider);
    final rawFilter = ref.watch(transactionFeedFilterProvider);
    final expensesEnabled =
        ref.watch(settingsProvider.select((s) => s.expensesEnabled));
    // When expenses are disabled the Çykdajylar chip is removed; if it was the
    // active filter, fall back to "all" so the segmented control stays valid.
    final filter =
        (!expensesEnabled && rawFilter == TransactionFeedFilter.expenses)
            ? TransactionFeedFilter.all
            : rawFilter;
    final searchQuery = ref.watch(transactionSearchQueryProvider);

    // Group items by date
    final groups = _groupByDate(items, l);

    return SafeArea(
      child: Column(
        children: [
          // ── App bar ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  l.recentTransactions,
                  style: AppTextStyles.title,
                ),
                const Spacer(),
              ],
            ),
          ),

          // ── Search bar ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) =>
                  ref.read(transactionSearchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: l.search,
                hintStyle: const TextStyle(
                  fontSize: 14,
                  color: AppColors.text3,
                ),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.text3, size: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: AppColors.text3),
                        tooltip: l.cancel,
                        onPressed: () {
                          _searchCtrl.clear();
                          ref
                              .read(transactionSearchQueryProvider.notifier)
                              .state = '';
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surface,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          ),

          // ── Segmented filter ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: HspSegmented<TransactionFeedFilter>(
              value: filter,
              options: [
                (TransactionFeedFilter.all, l.all),
                (TransactionFeedFilter.transactions, l.payments),
                if (expensesEnabled)
                  (TransactionFeedFilter.expenses, l.expenses),
              ],
              onChanged: (v) =>
                  ref.read(transactionFeedFilterProvider.notifier).state = v,
            ),
          ),

          // ── Transaction feed ──────────────────────────────────
          Expanded(
            child: items.isEmpty
                ? EmptyStateWidget(
                    message: l.emptyEntries,
                    actionLabel: l.addEntry,
                    onAction: () => guardedAdd(
                      context,
                      ref,
                      canAdd: ref.read(canAddLedgerRecordProvider),
                      route: '/app/entries/new',
                      reason: l.upgradeFreeLimitReached,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: groups.length,
                    itemBuilder: (context, gi) {
                      final group = groups[gi];
                      return _DateGroup(
                        label: group.label,
                        items: group.items,
                        displayCurrency: displayCurrency,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Group transaction items by date
  List<_TransactionGroup> _groupByDate(
    List<TransactionListItem> items,
    AppLocalizations l,
  ) {
    if (items.isEmpty) return [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    // Numeric format is locale-independent, matching the rest of the app
    // (payments, kassa, recycle bin) so RU/TM users never see English labels.
    final dateFmt = DateFormat('dd.MM.yyyy');

    final map = <String, List<TransactionListItem>>{};
    final order = <String>[];

    for (final item in items) {
      final d = DateTime(item.date.year, item.date.month, item.date.day);
      final String label;
      if (d == today) {
        label = l.today;
      } else if (d == yesterday) {
        label = '${l.yesterday} · ${dateFmt.format(d)}';
      } else {
        label = dateFmt.format(d);
      }

      if (!map.containsKey(label)) {
        map[label] = [];
        order.add(label);
      }
      map[label]!.add(item);
    }

    return order
        .map((label) => _TransactionGroup(label: label, items: map[label]!))
        .toList();
  }
}

final currentTransactionCurrencyProvider = Provider<String>((ref) {
  return currentTransactionCurrency(ref);
});

// ── Data model ─────────────────────────────────────────────────────────────

class _TransactionGroup {
  final String label;
  final List<TransactionListItem> items;
  const _TransactionGroup({required this.label, required this.items});
}

// ── Date group with card ────────────────────────────────────────────────────

class _DateGroup extends StatelessWidget {
  final String label;
  final List<TransactionListItem> items;
  final String displayCurrency;

  const _DateGroup({
    required this.label,
    required this.items,
    required this.displayCurrency,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date label (caption style)
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              label.toUpperCase(),
              style: AppTextStyles.overline,
            ),
          ),

          // Grouped card
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A071512),
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Divider(height: 1, color: AppColors.divider),
                    ),
                  _TransactionRow(
                    item: items[i],
                    displayCurrency: displayCurrency,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Transaction row ─────────────────────────────────────────────────────────

class _TransactionRow extends ConsumerWidget {
  final TransactionListItem item;
  final String displayCurrency;

  const _TransactionRow({
    required this.item,
    required this.displayCurrency,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final isIn = !item.isOutgoing;
    final isEntry = item.isEntry;
    final isExpense = item.isExpense;
    final timeFmt = DateFormat('HH:mm');

    // Determine subtitle based on item type
    late final String subtitle;
    if (isEntry) {
      subtitle = item.entry!.entryType == EntryType.receivable
          ? l.receivable
          : l.payable;
    } else if (isExpense) {
      // Get category label from expense: resolve the category by FK id
      final categoriesAsync = ref.watch(allExpenseCategoriesProvider);
      subtitle = categoriesAsync.when(
        data: (categories) {
          final categoryMap = {for (final cat in categories) cat.id: cat};
          final category = categoryMap[item.expense!.categoryId];
          if (category != null) {
            return expenseCategoryLabel(category, l);
          }
          return ''; // Fallback to empty string instead of raw id
        },
        loading: () => '',
        error: (_, __) => '',
      );
    } else {
      subtitle =
          item.payment!.direction.name == 'received' ? l.received : l.sent;
    }

    // Determine icon based on item type
    final iconData = isEntry
        ? Icons.description_rounded
        : isExpense
            ? Icons.trending_down_rounded
            : (isIn ? Icons.call_received_rounded : Icons.call_made_rounded);

    final iconVariant = isExpense
        ? HspIconBoxVariant.negative
        : isIn
            ? HspIconBoxVariant.primary
            : HspIconBoxVariant.negative;

    return InkWell(
      onTap: () {
        if (isEntry) {
          final contactId = item.contactId;
          context.push(contactId == null
              ? '/app/entries/${item.id}/edit'
              : '/app/entries/${item.id}/edit?contactId=$contactId');
        } else if (isExpense) {
          context.push('/app/expenses/${item.id}/edit');
        } else {
          context.push(
            '/app/payments/${item.id}/edit?contactId=${item.contactId}',
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            HspIconBox(
              icon: iconData,
              variant: iconVariant,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isExpense
                        ? _getTitleForExpense(context, ref)
                        : (item.contact?.name ?? _walkInTitle(l)),
                    style: AppTextStyles.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        subtitle,
                        style: AppTextStyles.caption,
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: AppColors.text3,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        timeFmt.format(item.date),
                        style: AppTextStyles.caption,
                      ),
                      if (!isEntry &&
                          !isExpense &&
                          (item.payment!.method == PaymentMethod.goods ||
                              item.payment!.method ==
                                  PaymentMethod.forgiven)) ...[
                        const SizedBox(width: 6),
                        PaymentMethodChip(method: item.payment!.method),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AmountDisplayWidget(
              amount: item.amountFor(displayCurrency),
              currency: displayCurrency,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: isExpense
                    ? AppColors.negativeOn
                    : (isIn ? AppColors.primary : AppColors.negativeOn),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Get title for expense: resolve category and get label
  String _getTitleForExpense(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(allExpenseCategoriesProvider);
    return categoriesAsync.when(
      data: (categories) {
        final categoryMap = {for (final cat in categories) cat.id: cat};
        final category = categoryMap[item.expense!.categoryId];
        if (category != null) {
          return expenseCategoryLabel(category, l);
        }
        return ''; // Fallback to empty string instead of raw id
      },
      loading: () => '',
      error: (_, __) => '',
    );
  }

  String _walkInTitle(AppLocalizations l) {
    if (!item.isEntry || item.entry!.contactId != null) return '-';
    return item.entry!.entryType == EntryType.receivable
        ? l.kassaKindSale
        : l.kassaRowCashBuy;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/hsp_status_chip.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';
import 'package:toy_depderi/features/contacts/domain/contact_statement.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payment_method_chip.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

/// Widgets that make up the contact-detail screen: the header stat boxes, the
/// net-balance headline, the combined entries+payments history feed (with its
/// row tiles), and the bottom action buttons. They are extracted here so the
/// screen file holds only layout + routing.

// ── Header chrome ────────────────────────────────────────────────────────────

/// One of the two outstanding-total boxes (receivable / payable) in the header.
class ContactStatBox extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final Color bgColor;

  const ContactStatBox({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Net "who owes whom" headline for a contact. Positive net → the contact owes
/// you (algy); negative → you owe them (bergi); zero → settled. Driven by the
/// same outstanding totals as the stat boxes, so it always reconciles.
class ContactNetBalanceBox extends StatelessWidget {
  final int net;
  final String amountText;

  const ContactNetBalanceBox(
      {super.key, required this.net, required this.amountText});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    final Color color;
    final Color bgColor;
    final String text;
    if (net > 0) {
      color = AppColors.primary;
      bgColor = AppColors.primarySoft;
      text = l.statementOwedToYou(amountText);
    } else if (net < 0) {
      color = AppColors.negativeOn;
      bgColor = AppColors.negativeSoft;
      text = l.statementYouOwe(amountText);
    } else {
      color = AppColors.text2;
      bgColor = AppColors.surfaceSoft;
      text = '${l.netBalance}: $amountText';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

// ── History feed ─────────────────────────────────────────────────────────────

HspStatus _entryToHspStatus(EntryStatus s) => switch (s) {
      EntryStatus.open => HspStatus.open,
      EntryStatus.partial => HspStatus.partial,
      EntryStatus.closed => HspStatus.closed,
      EntryStatus.overpaid => HspStatus.closed,
    };

/// Combined entries + payments for a contact, merged into one date-sorted list.
/// Replaces the former two-tab layout — debts and payments now share one feed
/// while remaining separate records under the hood (balances unaffected).
class ContactHistoryFeed extends ConsumerWidget {
  final String contactId;

  const ContactHistoryFeed({super.key, required this.contactId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final entriesAsync = ref.watch(entriesByContactProvider(contactId));
    final paymentsAsync = ref.watch(paymentsByContactProvider(contactId));
    final now = DateTime.now();

    if (entriesAsync.isLoading || paymentsAsync.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (entriesAsync.hasError || paymentsAsync.hasError) {
      return const Center(
        child: Icon(Icons.error_outline, color: AppColors.negative),
      );
    }

    final entries = entriesAsync.valueOrNull ?? const <Entry>[];
    final payments = paymentsAsync.valueOrNull ?? const <Payment>[];

    if (entries.isEmpty && payments.isEmpty) {
      return EmptyStateWidget(message: l.emptyEntries);
    }

    final statement = buildContactStatement(
      entries: entries,
      payments: payments,
      displayCurrency: settings.displayCurrency,
    );

    // Allocation rows grouped by payment, so each Töleg can show which debts it
    // settled (FIFO sub-lines).
    final allocationRows =
        ref.watch(paymentAllocationRowsProvider).valueOrNull ?? const [];
    final allocationsByPayment = <String, List<PaymentAllocationRow>>{};
    for (final row in allocationRows) {
      (allocationsByPayment[row.paymentId] ??= []).add(row);
    }
    // Per-entry allocated totals, so a partial entry can show how much is still
    // outstanding (gross amount minus what payments have settled).
    final allocationTotalsByEntry =
        buildAllocationTotalsByEntryFromRows(allocationRows);

    return ListView.separated(
      // The action bar lives in the Scaffold's bottomNavigationBar slot now, so
      // the list no longer needs a large inset to clear floating buttons.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: statement.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final event = statement[i];
        if (event.isEntry) {
          final entry = event.entry!;
          final isOverdue = entry.dueDate != null &&
              entry.dueDate!.isBefore(now) &&
              entry.status != EntryStatus.closed;
          // Remaining (in the display currency) for partially-settled entries.
          int? remaining;
          if (entry.status == EntryStatus.partial) {
            final allocated =
                allocationTotalsByEntry[entry.id] ?? EntryAllocationTotals.zero;
            final allocatedDisplay = settings.displayCurrency == 'USD'
                ? allocated.amountUsd
                : allocated.amountTmt;
            final r = event.amount - allocatedDisplay;
            if (r > 0) remaining = r;
          }
          return _EntryTile(
            entry: entry,
            amount: event.amount,
            currency: settings.displayCurrency,
            isOverdue: isOverdue,
            contactId: contactId,
            runningBalance: event.runningBalance,
            remainingAmount: remaining,
          );
        }
        final payment = event.payment!;
        return _PaymentTile(
          payment: payment,
          amount: event.amount,
          displayCurrency: settings.displayCurrency,
          contactId: contactId,
          runningBalance: event.runningBalance,
          allocations: allocationsByPayment[payment.id] ?? const [],
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  final Entry entry;
  final int amount;
  final String currency;
  final bool isOverdue;
  final String contactId;
  final int runningBalance;

  /// Outstanding amount (display currency) for a partial entry, or null when
  /// the entry is open/closed and no remainder line should show.
  final int? remainingAmount;

  const _EntryTile({
    required this.entry,
    required this.amount,
    required this.currency,
    required this.isOverdue,
    required this.contactId,
    required this.runningBalance,
    this.remainingAmount,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isReceivable = entry.entryType == EntryType.receivable;
    final currencyService = CurrencyService();

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () =>
            context.push('/app/entries/${entry.id}/edit?contactId=$contactId'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              HspIconBox(
                icon: isReceivable
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                variant: isReceivable
                    ? HspIconBoxVariant.primary
                    : HspIconBoxVariant.negative,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currencyService.formatAmount(amount, currency),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isReceivable
                            ? AppColors.primary
                            : AppColors.negativeOn,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (isOverdue) ...[
                          const HspStatusChip(status: HspStatus.overdue),
                          const SizedBox(width: 6),
                        ] else
                          HspStatusChip(
                              status: _entryToHspStatus(entry.status)),
                        if (entry.dueDate != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '${entry.dueDate!.day.toString().padLeft(2, '0')}.${entry.dueDate!.month.toString().padLeft(2, '0')}.${entry.dueDate!.year}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text3,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (remainingAmount != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${l.remainingLabel}: ${currencyService.formatAmount(remainingAmount!, currency)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _RunningBalanceLabel(balance: runningBalance, currency: currency),
              const SizedBox(width: 2),
              PopupMenuButton<_TransactionAction>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: AppColors.text3,
                ),
                onSelected: (action) async {
                  switch (action) {
                    case _TransactionAction.edit:
                      context.push(
                          '/app/entries/${entry.id}/edit?contactId=$contactId');
                      break;
                    case _TransactionAction.delete:
                      await _deleteEntry(context, entry);
                      break;
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _TransactionAction.edit,
                    child: Text(l.edit),
                  ),
                  PopupMenuItem(
                    value: _TransactionAction.delete,
                    child: Text(l.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteEntry(BuildContext context, Entry entry) async {
    final l = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context);
    if (!context.mounted) return;

    final confirmed = await ConfirmationDialog.show(
      context,
      title: l.delete,
      body: l.moveToRecycleBinQuestion,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (confirmed) {
      try {
        await container.read(entriesDaoProvider).softDelete(entry.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.movedToRecycleBin)),
        );
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.deleteError)),
        );
      }
    }
  }
}

class _PaymentTile extends StatelessWidget {
  final Payment payment;
  final int amount;
  final String displayCurrency;
  final String contactId;
  final int runningBalance;
  final List<PaymentAllocationRow> allocations;

  const _PaymentTile({
    required this.payment,
    required this.amount,
    required this.displayCurrency,
    required this.contactId,
    required this.runningBalance,
    required this.allocations,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isReceived = payment.direction.name == 'received';
    final currencyService = CurrencyService();

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context
            .push('/app/payments/${payment.id}/edit?contactId=$contactId'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              HspIconBox(
                icon: isReceived
                    ? Icons.call_received_rounded
                    : Icons.call_made_rounded,
                variant: isReceived
                    ? HspIconBoxVariant.primary
                    : HspIconBoxVariant.negative,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currencyService.formatAmount(amount, displayCurrency),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isReceived
                            ? AppColors.primary
                            : AppColors.negativeOn,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${payment.paymentDate.day.toString().padLeft(2, '0')}.${payment.paymentDate.month.toString().padLeft(2, '0')}.${payment.paymentDate.year}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text3,
                      ),
                    ),
                    if (payment.method == PaymentMethod.goods ||
                        payment.method == PaymentMethod.forgiven) ...[
                      const SizedBox(height: 4),
                      PaymentMethodChip(method: payment.method),
                    ],
                    if (allocations.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _AllocationSubLines(
                        allocations: allocations,
                        displayCurrency: displayCurrency,
                      ),
                    ],
                  ],
                ),
              ),
              _RunningBalanceLabel(
                  balance: runningBalance, currency: displayCurrency),
              const SizedBox(width: 2),
              PopupMenuButton<_TransactionAction>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: AppColors.text3,
                ),
                onSelected: (action) async {
                  switch (action) {
                    case _TransactionAction.edit:
                      context.push(
                          '/app/payments/${payment.id}/edit?contactId=$contactId');
                      break;
                    case _TransactionAction.delete:
                      await _deletePayment(context);
                      break;
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _TransactionAction.edit,
                    child: Text(l.edit),
                  ),
                  PopupMenuItem(
                    value: _TransactionAction.delete,
                    child: Text(l.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deletePayment(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context);
    if (!context.mounted) return;

    final confirmed = await ConfirmationDialog.show(
      context,
      title: l.delete,
      body: l.moveToRecycleBinQuestion,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (confirmed) {
      try {
        await container.read(paymentsDaoProvider).softDelete(payment.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.movedToRecycleBin)),
        );
      } on StateError {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.paymentDeleteBlocked)),
        );
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.deleteError)),
        );
      }
    }
  }
}

/// Right-aligned running balance shown on each statement row. Positive → the
/// contact owes you (algy, primary colour); negative → you owe them (bergi,
/// negative colour); zero → settled (muted). The top-most row's value equals
/// the contact's net headline.
class _RunningBalanceLabel extends StatelessWidget {
  final int balance;
  final String currency;

  const _RunningBalanceLabel({required this.balance, required this.currency});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final currencyService = CurrencyService();
    final Color color = balance > 0
        ? AppColors.primary
        : balance < 0
            ? AppColors.negativeOn
            : AppColors.text3;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          l.statementBalanceLabel,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.text3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          currencyService.formatAmount(balance.abs(), currency),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// FIFO settlement breakdown shown under a payment: which debt amounts this
/// Töleg was applied to. Derived from the persisted allocation rows, so it
/// mirrors exactly how the balance was reduced.
class _AllocationSubLines extends StatelessWidget {
  final List<PaymentAllocationRow> allocations;
  final String displayCurrency;

  const _AllocationSubLines({
    required this.allocations,
    required this.displayCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final currencyService = CurrencyService();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.statementSettledLabel,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.text3,
          ),
        ),
        const SizedBox(height: 2),
        ...allocations.map((a) {
          final applied = displayCurrency == 'USD'
              ? a.appliedAmountUsd
              : a.appliedAmountTmt;
          return Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.subdirectory_arrow_right_rounded,
                  size: 14,
                  color: AppColors.text3,
                ),
                const SizedBox(width: 4),
                Text(
                  currencyService.formatAmount(applied, displayCurrency),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text2,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ── Bottom action bar ────────────────────────────────────────────────────────

/// Large action button for the contact's bottom bar (Aldym / Berdim).
class ContactBigActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bg;
  final VoidCallback onTap;

  const ContactBigActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Secondary credit-goods button for the contact's bottom bar.
class ContactSmallActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const ContactSmallActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.text2, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _TransactionAction { edit, delete }

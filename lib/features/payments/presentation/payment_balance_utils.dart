import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation.dart';

class EntryAllocationTotals {
  final int entryCurrencyAmount;
  final int amountTmt;
  final int amountUsd;

  const EntryAllocationTotals({
    required this.entryCurrencyAmount,
    required this.amountTmt,
    required this.amountUsd,
  });

  static const zero = EntryAllocationTotals(
    entryCurrencyAmount: 0,
    amountTmt: 0,
    amountUsd: 0,
  );
}

class CreditBalanceBreakdown {
  final int receivable;
  final int payable;

  const CreditBalanceBreakdown({
    required this.receivable,
    required this.payable,
  });

  static const zero = CreditBalanceBreakdown(receivable: 0, payable: 0);
}

Map<String, EntryAllocationTotals> buildAllocationTotalsByEntryFromRows(
  Iterable<PaymentAllocationRow> rows,
) {
  final totals = <String, EntryAllocationTotals>{};
  for (final row in rows) {
    final current = totals[row.entryId] ?? EntryAllocationTotals.zero;
    totals[row.entryId] = EntryAllocationTotals(
      entryCurrencyAmount:
          current.entryCurrencyAmount + row.appliedAmountEntryCurrency,
      amountTmt: current.amountTmt + row.appliedAmountTmt,
      amountUsd: current.amountUsd + row.appliedAmountUsd,
    );
  }
  return totals;
}

Map<String, EntryAllocationTotals> buildAllocationTotalsByEntryFromAllocations(
  Iterable<PaymentAllocation> allocations,
) {
  final totals = <String, EntryAllocationTotals>{};
  for (final allocation in allocations) {
    final current = totals[allocation.entryId] ?? EntryAllocationTotals.zero;
    totals[allocation.entryId] = EntryAllocationTotals(
      entryCurrencyAmount:
          current.entryCurrencyAmount + allocation.appliedAmountEntryCurrency,
      amountTmt: current.amountTmt + allocation.appliedAmountTmt,
      amountUsd: current.amountUsd + allocation.appliedAmountUsd,
    );
  }
  return totals;
}

Entry resolveOutstandingEntry(
  Entry entry,
  EntryAllocationTotals totals,
) {
  // A cash-settled entry is paid the instant it is created — the kassa records
  // the money movement, so nothing is owed. It must never count as outstanding
  // regardless of payment allocations, otherwise a "paid now" sale would inflate
  // the contact's balance. (dueCash and due remain real debts.)
  if (entry.settlementType == SettlementType.cash) {
    return entry.copyWith(
      amount: 0,
      amountTmt: 0,
      amountUsd: 0,
      status: EntryStatus.closed,
    );
  }

  final remainingAmount = _remaining(entry.amount, totals.entryCurrencyAmount);
  final remainingAmountTmt = _remaining(entry.amountTmt, totals.amountTmt);
  final remainingAmountUsd = _remaining(entry.amountUsd, totals.amountUsd);

  final hasAnyAllocation = totals.entryCurrencyAmount > 0;
  final newStatus = remainingAmount == 0
      ? EntryStatus.closed
      : hasAnyAllocation || entry.status == EntryStatus.partial
          ? EntryStatus.partial
          : EntryStatus.open;

  return entry.copyWith(
    amount: remainingAmount,
    amountTmt: remainingAmountTmt,
    amountUsd: remainingAmountUsd,
    status: newStatus,
  );
}

List<Entry> resolveOutstandingEntriesFromRows({
  required List<Entry> entries,
  required List<PaymentAllocationRow> allocationRows,
  bool excludeClosed = true,
}) {
  final totals = buildAllocationTotalsByEntryFromRows(allocationRows);
  return _resolveOutstandingEntries(
    entries: entries,
    allocationTotals: totals,
    excludeClosed: excludeClosed,
  );
}

List<Entry> resolveOutstandingEntriesFromAllocations({
  required List<Entry> entries,
  required List<PaymentAllocation> allocations,
  bool excludeClosed = true,
}) {
  final totals = buildAllocationTotalsByEntryFromAllocations(allocations);
  return _resolveOutstandingEntries(
    entries: entries,
    allocationTotals: totals,
    excludeClosed: excludeClosed,
  );
}

int amountInDisplayCurrency(Entry entry, String displayCurrency) {
  return displayCurrency == 'USD' ? entry.amountUsd : entry.amountTmt;
}

int creditRemainingInDisplayCurrency(
  CreditBalance credit,
  String displayCurrency,
) {
  final currencyService = CurrencyService();
  return displayCurrency == 'USD'
      ? currencyService.toUsd(
          credit.remainingAmount,
          credit.currency,
          credit.rate,
        )
      : currencyService.toTmt(
          credit.remainingAmount,
          credit.currency,
          credit.rate,
        );
}

int creditRowRemainingInDisplayCurrency(
  CreditBalanceRow credit,
  String displayCurrency,
) {
  final currencyService = CurrencyService();
  return displayCurrency == 'USD'
      ? currencyService.toUsd(
          credit.remainingAmount,
          credit.currency,
          credit.rate,
        )
      : currencyService.toTmt(
          credit.remainingAmount,
          credit.currency,
          credit.rate,
        );
}

CreditBalanceBreakdown summarizeCreditBalances({
  required Iterable<CreditBalance> credits,
  required Map<String, PaymentDirection> paymentDirectionBySourcePaymentId,
  required String displayCurrency,
}) {
  var receivable = 0;
  var payable = 0;

  for (final credit in credits) {
    final direction = paymentDirectionBySourcePaymentId[credit.sourcePaymentId];
    if (direction == null) {
      continue;
    }

    final amount = creditRemainingInDisplayCurrency(credit, displayCurrency);
    if (direction == PaymentDirection.sent) {
      receivable += amount;
    } else {
      payable += amount;
    }
  }

  return CreditBalanceBreakdown(receivable: receivable, payable: payable);
}

CreditBalanceBreakdown summarizeCreditBalanceRows({
  required Iterable<CreditBalanceRow> credits,
  required Map<String, PaymentDirection> paymentDirectionBySourcePaymentId,
  required String displayCurrency,
}) {
  var receivable = 0;
  var payable = 0;

  for (final credit in credits) {
    final direction = paymentDirectionBySourcePaymentId[credit.sourcePaymentId];
    if (direction == null) {
      continue;
    }

    final amount = creditRowRemainingInDisplayCurrency(credit, displayCurrency);
    if (direction == PaymentDirection.sent) {
      receivable += amount;
    } else {
      payable += amount;
    }
  }

  return CreditBalanceBreakdown(receivable: receivable, payable: payable);
}

List<Entry> _resolveOutstandingEntries({
  required List<Entry> entries,
  required Map<String, EntryAllocationTotals> allocationTotals,
  required bool excludeClosed,
}) {
  final resolved = entries
      .map(
        (entry) => resolveOutstandingEntry(
          entry,
          allocationTotals[entry.id] ?? EntryAllocationTotals.zero,
        ),
      )
      .toList(growable: false);

  if (!excludeClosed) {
    return resolved;
  }

  return resolved
      .where((entry) => entry.status != EntryStatus.closed)
      .toList(growable: false);
}

List<Entry> resolveOutstandingEntriesFromRowsAndAllocations({
  required List<Entry> entries,
  required List<PaymentAllocationRow> allocationRows,
  required List<PaymentAllocation> allocations,
  bool excludeClosed = true,
}) {
  final rowTotals = buildAllocationTotalsByEntryFromRows(allocationRows);
  final allocationTotals =
      buildAllocationTotalsByEntryFromAllocations(allocations);
  final mergedTotals = <String, EntryAllocationTotals>{
    ...rowTotals,
  };

  for (final entry in entries) {
    final rowTotal = rowTotals[entry.id] ?? EntryAllocationTotals.zero;
    final allocationTotal =
        allocationTotals[entry.id] ?? EntryAllocationTotals.zero;
    mergedTotals[entry.id] = EntryAllocationTotals(
      entryCurrencyAmount:
          rowTotal.entryCurrencyAmount + allocationTotal.entryCurrencyAmount,
      amountTmt: rowTotal.amountTmt + allocationTotal.amountTmt,
      amountUsd: rowTotal.amountUsd + allocationTotal.amountUsd,
    );
  }

  return _resolveOutstandingEntries(
    entries: entries,
    allocationTotals: mergedTotals,
    excludeClosed: excludeClosed,
  );
}

int _remaining(int total, int applied) {
  final remaining = total - applied;
  return remaining.clamp(0, total);
}

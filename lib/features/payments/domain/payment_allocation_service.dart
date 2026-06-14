import 'package:uuid/uuid.dart';
import '../../entries/domain/entry.dart';
import '../../entries/domain/entry_status.dart';
import '../../entries/domain/entry_type.dart';
import '../../../core/services/currency_service.dart';
import 'allocation_result.dart';
import 'credit_balance.dart';
import 'credit_balance_status.dart';
import 'credit_balance_type.dart';
import 'payment.dart';
import 'payment_allocation.dart';
import 'payment_direction.dart';

class PaymentAllocationService {
  final CurrencyService _currencyService;

  PaymentAllocationService({CurrencyService? currencyService})
      : _currencyService = currencyService ?? CurrencyService();

  // KNOWN LIMITATION — cross-currency rounding.
  // When the payment and an entry use different currencies, amounts are
  // converted between integer-cent TMT and USD at [payment.rate]. Each
  // conversion rounds to the nearest cent, so for a fractional rate there is
  // NO scheme that keeps both sides exact: closing N entries can forgive a few
  // cents more (or less) of debt than the payment is strictly worth, and a
  // residue of a cent or two can surface as a tiny [CreditBalance]. This is an
  // inherent modelling tradeoff, not a bug to silently "fix" — changing which
  // side absorbs the rounding (payment vs. entry) is a product decision.
  AllocationResult allocate({
    required Payment payment,
    required List<Entry> openEntries,
  }) {
    // Step 1: Filter entries by direction
    final targetEntryType = payment.direction == PaymentDirection.received
        ? EntryType.receivable
        : EntryType.payable;

    final eligibleEntries = openEntries
        .where((e) => e.entryType == targetEntryType)
        .toList();

    // Step 2: Sort — same currency first, then oldest entryDate first within each group
    eligibleEntries.sort((a, b) {
      final aSameCurrency = a.currency == payment.currency ? 0 : 1;
      final bSameCurrency = b.currency == payment.currency ? 0 : 1;
      if (aSameCurrency != bSameCurrency) {
        return aSameCurrency.compareTo(bSameCurrency);
      }
      return a.entryDate.compareTo(b.entryDate);
    });

    // Step 3: Allocate
    var remainingPayment = payment.amount; // in payment.currency
    final allocations = <PaymentAllocation>[];
    final updatedEntries = <Entry>[];
    final now = DateTime.now();
    const uuid = Uuid();

    for (final entry in eligibleEntries) {
      if (remainingPayment <= 0) break;

      // Convert payment remaining to entry currency
      final int remainingInEntryCurrency;
      if (payment.currency == entry.currency) {
        remainingInEntryCurrency = remainingPayment;
      } else if (payment.currency == 'USD' && entry.currency == 'TMT') {
        // USD payment → TMT entry: convert USD to TMT
        remainingInEntryCurrency =
            _currencyService.toTmt(remainingPayment, 'USD', payment.rate);
      } else if (payment.currency == 'TMT' && entry.currency == 'USD') {
        // TMT payment → USD entry: convert TMT to USD
        remainingInEntryCurrency =
            _currencyService.toUsd(remainingPayment, 'TMT', payment.rate);
      } else {
        remainingInEntryCurrency = remainingPayment;
      }

      final entryOutstanding = entry.amount;
      final int appliedInEntryCurrency;
      final EntryStatus newStatus;

      if (remainingInEntryCurrency >= entryOutstanding) {
        // Fully covers this entry
        appliedInEntryCurrency = entryOutstanding;
        newStatus = EntryStatus.closed;
      } else {
        // Partial coverage
        appliedInEntryCurrency = remainingInEntryCurrency;
        newStatus = EntryStatus.partial;
      }

      // Compute applied amounts in both currencies
      final int appliedAmountTmt;
      final int appliedAmountUsd;

      if (entry.currency == 'TMT') {
        appliedAmountTmt = appliedInEntryCurrency;
        appliedAmountUsd = _currencyService.toUsd(
            appliedInEntryCurrency, 'TMT', payment.rate);
      } else {
        // entry.currency == 'USD'
        appliedAmountUsd = appliedInEntryCurrency;
        appliedAmountTmt = _currencyService.toTmt(
            appliedInEntryCurrency, 'USD', payment.rate);
      }

      allocations.add(PaymentAllocation(
        id: uuid.v4(),
        paymentId: payment.id,
        entryId: entry.id,
        appliedAmountEntryCurrency: appliedInEntryCurrency,
        appliedAmountTmt: appliedAmountTmt,
        appliedAmountUsd: appliedAmountUsd,
        appliedRate: payment.rate,
        createdAt: now,
      ));

      updatedEntries.add(entry.copyWith(
        status: newStatus,
        updatedAt: now,
      ));

      // Deduct from remaining payment (convert back to payment currency)
      if (payment.currency == entry.currency) {
        remainingPayment -= appliedInEntryCurrency;
      } else if (payment.currency == 'USD' && entry.currency == 'TMT') {
        // Applied TMT → deduct USD equivalent
        remainingPayment -= appliedAmountUsd;
      } else if (payment.currency == 'TMT' && entry.currency == 'USD') {
        // Applied USD → deduct TMT equivalent
        remainingPayment -= appliedAmountTmt;
      } else {
        remainingPayment -= appliedInEntryCurrency;
      }
    }

    // Step 4: Handle overpayment / no entries
    CreditBalance? newCreditBalance;
    if (remainingPayment > 0) {
      // Compute TMT and USD for the excess
      final excessAmountTmt = _currencyService.toTmt(
          remainingPayment, payment.currency, payment.rate);
      final excessAmountUsd = _currencyService.toUsd(
          remainingPayment, payment.currency, payment.rate);

      newCreditBalance = CreditBalance(
        id: uuid.v4(),
        contactId: payment.contactId,
        sourcePaymentId: payment.id,
        currency: payment.currency,
        rate: payment.rate,
        originalAmount: remainingPayment,
        remainingAmount: remainingPayment,
        amountTmt: excessAmountTmt,
        amountUsd: excessAmountUsd,
        creditType: CreditBalanceType.overpayment,
        status: CreditBalanceStatus.open,
        createdAt: now,
        updatedAt: now,
      );
    }

    return AllocationResult(
      allocations: allocations,
      updatedEntries: updatedEntries,
      newCreditBalance: newCreditBalance,
    );
  }
}

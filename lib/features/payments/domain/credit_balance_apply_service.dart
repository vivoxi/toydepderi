import '../../../core/services/currency_service.dart';
import '../../entries/domain/entry.dart';
import '../../entries/domain/entry_status.dart';
import 'credit_balance.dart';
import 'credit_balance_status.dart';

/// Result of applying a credit balance to an entry.
class CreditApplyResult {
  final Entry updatedEntry;
  final CreditBalance updatedCredit;
  final int appliedAmount; // amount actually applied (in credit's currency)
  final int appliedAmountEntryCurrency;
  final int appliedAmountTmt;
  final int appliedAmountUsd;
  final double appliedRate;

  const CreditApplyResult({
    required this.updatedEntry,
    required this.updatedCredit,
    required this.appliedAmount,
    required this.appliedAmountEntryCurrency,
    required this.appliedAmountTmt,
    required this.appliedAmountUsd,
    required this.appliedRate,
  });
}

class CreditBalanceApplyService {
  final CurrencyService _currencyService;

  CreditBalanceApplyService({CurrencyService? currencyService})
      : _currencyService = currencyService ?? CurrencyService();

  /// Applies [credit] to [entry] as much as possible.
  /// Returns updated entry + updated credit balance.
  CreditApplyResult apply({
    required CreditBalance credit,
    required Entry entry,
    double? exchangeRate, // required when credit.currency != entry.currency
  }) {
    // Rule 4: Cannot apply used credit
    if (credit.status == CreditBalanceStatus.used) {
      throw StateError(
        'Cannot apply a credit balance that has already been fully used.',
      );
    }

    // Rule 3: Cross-currency requires exchangeRate
    if (credit.currency != entry.currency && exchangeRate == null) {
      throw ArgumentError(
        'exchangeRate must be provided when credit.currency (${credit.currency}) '
        'differs from entry.currency (${entry.currency}).',
      );
    }

    // Convert credit's remaining amount to entry's currency
    final int creditInEntryCurrency;
    if (credit.currency == entry.currency) {
      creditInEntryCurrency = credit.remainingAmount;
    } else if (credit.currency == 'USD' && entry.currency == 'TMT') {
      creditInEntryCurrency =
          _currencyService.toTmt(credit.remainingAmount, 'USD', exchangeRate!);
    } else if (credit.currency == 'TMT' && entry.currency == 'USD') {
      creditInEntryCurrency =
          _currencyService.toUsd(credit.remainingAmount, 'TMT', exchangeRate!);
    } else {
      // Generic fallback: treat as same-currency
      creditInEntryCurrency = credit.remainingAmount;
    }

    final now = DateTime.now();
    final appliedRate = exchangeRate ?? credit.rate;

    if (creditInEntryCurrency >= entry.amount) {
      // Rule 1: Full coverage
      final int newRemaining;
      if (credit.currency == entry.currency) {
        newRemaining = credit.remainingAmount - entry.amount;
      } else if (credit.currency == 'USD' && entry.currency == 'TMT') {
        // Deduct the USD equivalent of the entry amount
        final rate = exchangeRate!;
        newRemaining =
            credit.remainingAmount - _currencyService.toUsd(entry.amount, 'TMT', rate);
      } else if (credit.currency == 'TMT' && entry.currency == 'USD') {
        final rate = exchangeRate!;
        newRemaining =
            credit.remainingAmount - _currencyService.toTmt(entry.amount, 'USD', rate);
      } else {
        newRemaining = credit.remainingAmount - entry.amount;
      }

      final newCreditStatus = newRemaining <= 0
          ? CreditBalanceStatus.used
          : CreditBalanceStatus.open;

      // appliedAmount is in credit's currency
      final int appliedAmount;
      if (credit.currency == entry.currency) {
        appliedAmount = entry.amount;
      } else if (credit.currency == 'USD' && entry.currency == 'TMT') {
        appliedAmount =
            _currencyService.toUsd(entry.amount, 'TMT', exchangeRate!);
      } else if (credit.currency == 'TMT' && entry.currency == 'USD') {
        appliedAmount =
            _currencyService.toTmt(entry.amount, 'USD', exchangeRate!);
      } else {
        appliedAmount = entry.amount;
      }

      final appliedAmountEntryCurrency = entry.amount;
      final appliedAmountTmt = entry.currency == 'TMT'
          ? appliedAmountEntryCurrency
          : _currencyService.toTmt(
              appliedAmountEntryCurrency,
              entry.currency,
              appliedRate,
            );
      final appliedAmountUsd = entry.currency == 'USD'
          ? appliedAmountEntryCurrency
          : _currencyService.toUsd(
              appliedAmountEntryCurrency,
              entry.currency,
              appliedRate,
            );

      return CreditApplyResult(
        updatedEntry: entry.copyWith(status: EntryStatus.closed),
        updatedCredit: credit.copyWith(
          remainingAmount: newRemaining < 0 ? 0 : newRemaining,
          status: newCreditStatus,
          updatedAt: now,
        ),
        appliedAmount: appliedAmount,
        appliedAmountEntryCurrency: appliedAmountEntryCurrency,
        appliedAmountTmt: appliedAmountTmt,
        appliedAmountUsd: appliedAmountUsd,
        appliedRate: appliedRate,
      );
    } else {
      // Rule 2: Partial coverage — credit is fully exhausted
      final int appliedAmount = credit.remainingAmount;
      final appliedAmountEntryCurrency = creditInEntryCurrency;
      final appliedAmountTmt = entry.currency == 'TMT'
          ? appliedAmountEntryCurrency
          : _currencyService.toTmt(
              appliedAmountEntryCurrency,
              entry.currency,
              appliedRate,
            );
      final appliedAmountUsd = entry.currency == 'USD'
          ? appliedAmountEntryCurrency
          : _currencyService.toUsd(
              appliedAmountEntryCurrency,
              entry.currency,
              appliedRate,
            );

      return CreditApplyResult(
        updatedEntry: entry.copyWith(status: EntryStatus.partial),
        updatedCredit: credit.copyWith(
          remainingAmount: 0,
          status: CreditBalanceStatus.used,
          updatedAt: now,
        ),
        appliedAmount: appliedAmount,
        appliedAmountEntryCurrency: appliedAmountEntryCurrency,
        appliedAmountTmt: appliedAmountTmt,
        appliedAmountUsd: appliedAmountUsd,
        appliedRate: appliedRate,
      );
    }
  }
}

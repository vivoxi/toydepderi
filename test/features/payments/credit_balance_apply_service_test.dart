import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_apply_service.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_type.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';

CreditBalance _makeCredit({
  required int remainingAmount,
  required String currency,
  CreditBalanceStatus status = CreditBalanceStatus.open,
}) {
  final now = DateTime.now();
  return CreditBalance(
    id: 'credit-1',
    contactId: 'contact-1',
    sourcePaymentId: 'pay-1',
    currency: currency,
    rate: 3.5,
    originalAmount: remainingAmount,
    remainingAmount: remainingAmount,
    amountTmt: currency == 'TMT' ? remainingAmount : (remainingAmount * 3.5).round(),
    amountUsd: currency == 'USD' ? remainingAmount : (remainingAmount / 3.5).round(),
    creditType: CreditBalanceType.overpayment,
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

Entry _makeEntry({
  required int amount,
  required String currency,
  EntryStatus status = EntryStatus.open,
}) {
  final now = DateTime.now();
  return Entry(
    id: 'entry-1',
    contactId: 'contact-1',
    entryType: EntryType.receivable,
    amount: amount,
    currency: currency,
    rate: 3.5,
    amountTmt: currency == 'TMT' ? amount : (amount * 3.5).round(),
    amountUsd: currency == 'USD' ? amount : (amount / 3.5).round(),
    settlementType: SettlementType.due,
    entryDate: DateTime(2024, 1, 1),
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late CreditBalanceApplyService service;

  setUp(() {
    service = CreditBalanceApplyService();
  });

  // ---------------------------------------------------------------------------
  // Test 1 — Full coverage, same currency TMT
  // Credit: 200 TMT remaining, open
  // Entry: 150 TMT open
  // Result: entry → closed; credit remaining = 50 TMT; credit status = open; appliedAmount = 150
  // ---------------------------------------------------------------------------
  test('Test 1: Full coverage, same currency TMT', () {
    final credit = _makeCredit(remainingAmount: 200, currency: 'TMT');
    final entry = _makeEntry(amount: 150, currency: 'TMT');

    final result = service.apply(credit: credit, entry: entry);

    expect(result.updatedEntry.status, EntryStatus.closed);
    expect(result.updatedCredit.remainingAmount, closeTo(50, 0.001));
    expect(result.updatedCredit.status, CreditBalanceStatus.open);
    expect(result.appliedAmount, closeTo(150, 0.001));
  });

  // ---------------------------------------------------------------------------
  // Test 2 — Exact match, same currency TMT
  // Credit: 150 TMT remaining, open
  // Entry: 150 TMT open
  // Result: entry → closed; credit remaining = 0; credit status = used; appliedAmount = 150
  // ---------------------------------------------------------------------------
  test('Test 2: Exact match, same currency TMT', () {
    final credit = _makeCredit(remainingAmount: 150, currency: 'TMT');
    final entry = _makeEntry(amount: 150, currency: 'TMT');

    final result = service.apply(credit: credit, entry: entry);

    expect(result.updatedEntry.status, EntryStatus.closed);
    expect(result.updatedCredit.remainingAmount, closeTo(0, 0.001));
    expect(result.updatedCredit.status, CreditBalanceStatus.used);
    expect(result.appliedAmount, closeTo(150, 0.001));
  });

  // ---------------------------------------------------------------------------
  // Test 3 — Partial coverage, same currency TMT
  // Credit: 100 TMT remaining, open
  // Entry: 300 TMT open
  // Result: entry → partial; credit remaining = 0; credit status = used; appliedAmount = 100
  // ---------------------------------------------------------------------------
  test('Test 3: Partial coverage, same currency TMT', () {
    final credit = _makeCredit(remainingAmount: 100, currency: 'TMT');
    final entry = _makeEntry(amount: 300, currency: 'TMT');

    final result = service.apply(credit: credit, entry: entry);

    expect(result.updatedEntry.status, EntryStatus.partial);
    expect(result.updatedCredit.remainingAmount, closeTo(0, 0.001));
    expect(result.updatedCredit.status, CreditBalanceStatus.used);
    expect(result.appliedAmount, closeTo(100, 0.001));
  });

  // ---------------------------------------------------------------------------
  // Test 4 — Cross-currency: USD credit applied to TMT entry
  // Credit: 100 USD remaining, open
  // Entry: 350 TMT open
  // exchangeRate: 3.5
  // Result: entry → closed; credit remaining = 0; credit status = used; appliedAmount = 100 USD
  // (100 USD × 3.5 = 350 TMT — exact match)
  // ---------------------------------------------------------------------------
  test('Test 4: Cross-currency USD credit applied to TMT entry (exact match)', () {
    final credit = _makeCredit(remainingAmount: 100, currency: 'USD');
    final entry = _makeEntry(amount: 350, currency: 'TMT');

    final result = service.apply(
      credit: credit,
      entry: entry,
      exchangeRate: 3.5,
    );

    expect(result.updatedEntry.status, EntryStatus.closed);
    expect(result.updatedCredit.remainingAmount, closeTo(0, 0.001));
    expect(result.updatedCredit.status, CreditBalanceStatus.used);
    expect(result.appliedAmount, closeTo(100, 0.001)); // in credit's currency (USD)
  });

  // ---------------------------------------------------------------------------
  // Test 5 — Apply to already-used credit throws StateError
  // Credit: 0 TMT remaining, status = used
  // Entry: 150 TMT open
  // Expected: throws StateError
  // ---------------------------------------------------------------------------
  test('Test 5: Applying a used credit throws StateError', () {
    final credit = _makeCredit(
      remainingAmount: 0,
      currency: 'TMT',
      status: CreditBalanceStatus.used,
    );
    final entry = _makeEntry(amount: 150, currency: 'TMT');

    expect(
      () => service.apply(credit: credit, entry: entry),
      throwsA(isA<StateError>()),
    );
  });

  // ---------------------------------------------------------------------------
  // Additional guard — cross-currency without exchangeRate throws ArgumentError
  // ---------------------------------------------------------------------------
  test('Cross-currency without exchangeRate throws ArgumentError', () {
    final credit = _makeCredit(remainingAmount: 100, currency: 'USD');
    final entry = _makeEntry(amount: 350, currency: 'TMT');

    expect(
      () => service.apply(credit: credit, entry: entry),
      throwsA(isA<ArgumentError>()),
    );
  });
}

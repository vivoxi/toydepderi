// Integration test: chains PaymentAllocationService (creates CreditBalance via overpayment)
// and CreditBalanceApplyService (applies that credit to a subsequent entry).
//
// Scenarios:
//   A. Credit exactly covers a new entry → entry closed, credit depleted
//   B. Credit partially covers a new entry → entry partial, credit depleted
//   C. Credit > new entry → entry closed, credit still has remainder

import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_apply_service.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Payment _makePayment({
  required int amount,
  required String currency,
  double rate = 3.5,
  PaymentDirection direction = PaymentDirection.received,
}) {
  final now = DateTime.now();
  return Payment(
    id: 'pay-1',
    contactId: 'contact-1',
    direction: direction,
    amount: amount,
    currency: currency,
    rate: rate,
    amountTmt: currency == 'TMT' ? amount : (amount * rate).round(),
    amountUsd: currency == 'USD' ? amount : (amount / rate).round(),
    method: PaymentMethod.cash,
    paymentDate: now,
    createdAt: now,
    updatedAt: now,
  );
}

Entry _makeEntry({
  required String id,
  required int amount,
  required String currency,
  double rate = 3.5,
  EntryType entryType = EntryType.receivable,
  EntryStatus status = EntryStatus.open,
}) {
  final now = DateTime.now();
  return Entry(
    id: id,
    contactId: 'contact-1',
    entryType: entryType,
    amount: amount,
    currency: currency,
    rate: rate,
    amountTmt: currency == 'TMT' ? amount : (amount * rate).round(),
    amountUsd: currency == 'USD' ? amount : (amount / rate).round(),
    settlementType: SettlementType.due,
    entryDate: DateTime(2024, 1, 1),
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  late PaymentAllocationService allocationService;
  late CreditBalanceApplyService applyService;

  setUp(() {
    allocationService = PaymentAllocationService();
    applyService = CreditBalanceApplyService();
  });

  // -------------------------------------------------------------------------
  // Scenario A — Credit exactly covers a new entry
  //
  // Step 1: 200 TMT payment against single 150 TMT entry → 50 TMT credit created
  // Step 2: new 50 TMT entry → credit applied → entry closed, credit used
  // -------------------------------------------------------------------------
  test('Scenario A: credit exactly covers new entry → entry closed, credit used', () {
    // Step 1 – Overpayment creates a CreditBalance
    final payment = _makePayment(amount: 200, currency: 'TMT');
    final entry1 = _makeEntry(id: 'e1', amount: 150, currency: 'TMT');
    final allocationResult = allocationService.allocate(
      payment: payment,
      openEntries: [entry1],
    );

    expect(allocationResult.newCreditBalance, isNotNull,
        reason: 'Expected overpayment to create a credit balance');
    final credit = allocationResult.newCreditBalance!;
    expect(credit.remainingAmount, closeTo(50, 0.001));
    expect(credit.status, CreditBalanceStatus.open);

    // Step 2 – Apply credit to a new 50 TMT entry
    final entry2 = _makeEntry(id: 'e2', amount: 50, currency: 'TMT');
    final applyResult = applyService.apply(credit: credit, entry: entry2);

    expect(applyResult.updatedEntry.status, EntryStatus.closed);
    expect(applyResult.updatedCredit.remainingAmount, closeTo(0, 0.001));
    expect(applyResult.updatedCredit.status, CreditBalanceStatus.used);
    expect(applyResult.appliedAmount, closeTo(50, 0.001));
  });

  // -------------------------------------------------------------------------
  // Scenario B — Credit partially covers a new entry
  //
  // Step 1: 200 TMT payment against single 150 TMT entry → 50 TMT credit
  // Step 2: new 200 TMT entry → credit covers only 50 → entry partial, credit used
  // -------------------------------------------------------------------------
  test('Scenario B: credit partially covers new entry → entry partial, credit used', () {
    // Step 1
    final payment = _makePayment(amount: 200, currency: 'TMT');
    final entry1 = _makeEntry(id: 'e1', amount: 150, currency: 'TMT');
    final allocationResult = allocationService.allocate(
      payment: payment,
      openEntries: [entry1],
    );

    final credit = allocationResult.newCreditBalance!;
    expect(credit.remainingAmount, closeTo(50, 0.001));

    // Step 2
    final entry2 = _makeEntry(id: 'e2', amount: 200, currency: 'TMT');
    final applyResult = applyService.apply(credit: credit, entry: entry2);

    expect(applyResult.updatedEntry.status, EntryStatus.partial);
    expect(applyResult.updatedCredit.remainingAmount, closeTo(0, 0.001));
    expect(applyResult.updatedCredit.status, CreditBalanceStatus.used);
    expect(applyResult.appliedAmount, closeTo(50, 0.001));
  });

  // -------------------------------------------------------------------------
  // Scenario C — Credit > new entry → entry closed, credit still has remainder
  //
  // Step 1: 300 TMT payment against single 100 TMT entry → 200 TMT credit
  // Step 2: new 75 TMT entry → entry closed, credit has 125 TMT remaining
  // -------------------------------------------------------------------------
  test('Scenario C: credit exceeds new entry → entry closed, credit still open with remainder', () {
    // Step 1
    final payment = _makePayment(amount: 300, currency: 'TMT');
    final entry1 = _makeEntry(id: 'e1', amount: 100, currency: 'TMT');
    final allocationResult = allocationService.allocate(
      payment: payment,
      openEntries: [entry1],
    );

    final credit = allocationResult.newCreditBalance!;
    expect(credit.remainingAmount, closeTo(200, 0.001));
    expect(credit.status, CreditBalanceStatus.open);

    // Step 2
    final entry2 = _makeEntry(id: 'e2', amount: 75, currency: 'TMT');
    final applyResult = applyService.apply(credit: credit, entry: entry2);

    expect(applyResult.updatedEntry.status, EntryStatus.closed);
    expect(applyResult.updatedCredit.remainingAmount, closeTo(125, 0.001));
    expect(applyResult.updatedCredit.status, CreditBalanceStatus.open);
    expect(applyResult.appliedAmount, closeTo(75, 0.001));
  });
}

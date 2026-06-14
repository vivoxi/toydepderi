import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_type.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';

Payment _makePayment({
  required int amount,
  required String currency,
  required double rate,
  required PaymentDirection direction,
  PaymentMethod method = PaymentMethod.cash,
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
    method: method,
    paymentDate: now,
    createdAt: now,
    updatedAt: now,
  );
}

Entry _makeEntry({
  required String id,
  required int amount,
  required String currency,
  required double rate,
  required EntryType entryType,
  EntryStatus status = EntryStatus.open,
  SettlementType settlementType = SettlementType.due,
  DateTime? entryDate,
}) {
  final now = DateTime.now();
  final date = entryDate ?? DateTime(2024, 1, 1);
  return Entry(
    id: id,
    contactId: 'contact-1',
    entryType: entryType,
    amount: amount,
    currency: currency,
    rate: rate,
    amountTmt: currency == 'TMT' ? amount : (amount * rate).round(),
    amountUsd: currency == 'USD' ? amount : (amount / rate).round(),
    settlementType: settlementType,
    entryDate: date,
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  late PaymentAllocationService service;

  setUp(() {
    service = PaymentAllocationService();
  });

  // ---------------------------------------------------------------------------
  // Scenario 1 — Exact match, same currency (TMT)
  // ---------------------------------------------------------------------------
  test('Scenario 1: Exact match, same currency TMT', () {
    final payment = _makePayment(
      amount: 500,
      currency: 'TMT',
      rate: 3.5,
      direction: PaymentDirection.received,
    );
    final entryA = _makeEntry(
      id: 'entry-a',
      amount: 500,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
      status: EntryStatus.open,
    );

    final result = service.allocate(payment: payment, openEntries: [entryA]);

    expect(result.allocations.length, 1);
    expect(result.updatedEntries.length, 1);
    expect(result.newCreditBalance, isNull);

    final alloc = result.allocations.first;
    expect(alloc.entryId, 'entry-a');
    expect(alloc.appliedAmountEntryCurrency, closeTo(500, 0.001));
    expect(alloc.appliedAmountTmt, closeTo(500, 0.001));
    expect(alloc.appliedAmountUsd, equals(143));
    expect(alloc.appliedRate, closeTo(3.5, 0.001));

    final updatedEntry = result.updatedEntries.first;
    expect(updatedEntry.id, 'entry-a');
    expect(updatedEntry.status, EntryStatus.closed);
  });

  // ---------------------------------------------------------------------------
  // Non-cash settlement — goods given against a payable. The method is
  // irrelevant to the allocation maths; this just proves goods flows through.
  // ---------------------------------------------------------------------------
  test('goods settlement of 300 against a 1000 payable leaves 700 (partial)',
      () {
    final payment = _makePayment(
      amount: 300,
      currency: 'TMT',
      rate: 1,
      direction: PaymentDirection.sent,
      method: PaymentMethod.goods,
    );
    final bergi = _makeEntry(
      id: 'bergi',
      amount: 1000,
      currency: 'TMT',
      rate: 1,
      entryType: EntryType.payable,
    );

    final result = service.allocate(payment: payment, openEntries: [bergi]);

    expect(result.newCreditBalance, isNull);
    expect(result.allocations.single.appliedAmountEntryCurrency,
        closeTo(300, 0.001));
    expect(result.updatedEntries.single.status, EntryStatus.partial);
  });

  // ---------------------------------------------------------------------------
  // Scenario 2 — Payment covers multiple entries, same currency
  // ---------------------------------------------------------------------------
  test('Scenario 2: Payment covers multiple entries, same currency TMT', () {
    final payment = _makePayment(
      amount: 700,
      currency: 'TMT',
      rate: 3.5,
      direction: PaymentDirection.received,
    );
    final entryA = _makeEntry(
      id: 'entry-a',
      amount: 300,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
      entryDate: DateTime(2024, 1, 1), // older
    );
    final entryB = _makeEntry(
      id: 'entry-b',
      amount: 400,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
      entryDate: DateTime(2024, 6, 1), // newer
    );

    final result = service.allocate(
      payment: payment,
      openEntries: [entryA, entryB],
    );

    expect(result.allocations.length, 2);
    expect(result.updatedEntries.length, 2);
    expect(result.newCreditBalance, isNull);

    final allocA = result.allocations.firstWhere((a) => a.entryId == 'entry-a');
    expect(allocA.appliedAmountEntryCurrency, closeTo(300, 0.001));

    final allocB = result.allocations.firstWhere((a) => a.entryId == 'entry-b');
    expect(allocB.appliedAmountEntryCurrency, closeTo(400, 0.001));

    final updatedA = result.updatedEntries.firstWhere((e) => e.id == 'entry-a');
    expect(updatedA.status, EntryStatus.closed);

    final updatedB = result.updatedEntries.firstWhere((e) => e.id == 'entry-b');
    expect(updatedB.status, EntryStatus.closed);
  });

  // ---------------------------------------------------------------------------
  // Scenario 3 — Partial payment (TMT)
  // ---------------------------------------------------------------------------
  test('Scenario 3: Partial payment TMT', () {
    final payment = _makePayment(
      amount: 300,
      currency: 'TMT',
      rate: 3.5,
      direction: PaymentDirection.received,
    );
    final entryA = _makeEntry(
      id: 'entry-a',
      amount: 500,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
    );

    final result = service.allocate(payment: payment, openEntries: [entryA]);

    expect(result.allocations.length, 1);
    expect(result.updatedEntries.length, 1);
    expect(result.newCreditBalance, isNull);

    final alloc = result.allocations.first;
    expect(alloc.entryId, 'entry-a');
    expect(alloc.appliedAmountEntryCurrency, closeTo(300, 0.001));

    final updatedEntry = result.updatedEntries.first;
    expect(updatedEntry.id, 'entry-a');
    expect(updatedEntry.status, EntryStatus.partial);
  });

  // ---------------------------------------------------------------------------
  // Scenario 4 — Overpayment creates credit balance (TMT)
  // ---------------------------------------------------------------------------
  test('Scenario 4: Overpayment creates credit balance TMT', () {
    final payment = _makePayment(
      amount: 600,
      currency: 'TMT',
      rate: 3.5,
      direction: PaymentDirection.received,
    );
    final entryA = _makeEntry(
      id: 'entry-a',
      amount: 500,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
    );

    final result = service.allocate(payment: payment, openEntries: [entryA]);

    expect(result.allocations.length, 1);
    expect(result.updatedEntries.length, 1);
    expect(result.newCreditBalance, isNotNull);

    final alloc = result.allocations.first;
    expect(alloc.appliedAmountEntryCurrency, closeTo(500, 0.001));

    final updatedEntry = result.updatedEntries.first;
    expect(updatedEntry.status, EntryStatus.closed);

    final credit = result.newCreditBalance!;
    expect(credit.currency, 'TMT');
    expect(credit.originalAmount, closeTo(100, 0.001));
    expect(credit.remainingAmount, closeTo(100, 0.001));
    expect(credit.amountTmt, closeTo(100, 0.001));
    expect(credit.amountUsd, equals(29));
    expect(credit.creditType, CreditBalanceType.overpayment);
    expect(credit.status, CreditBalanceStatus.open);
    expect(credit.sourcePaymentId, 'pay-1');
    expect(credit.contactId, 'contact-1');
  });

  test(
    'Sequential payments use remaining outstanding amount and create credit for excess',
    () {
      final entry = _makeEntry(
        id: 'entry-seq',
        amount: 1000,
        currency: 'USD',
        rate: 20,
        entryType: EntryType.payable,
      );

      final firstPayment = _makePayment(
        amount: 700,
        currency: 'USD',
        rate: 20,
        direction: PaymentDirection.sent,
      );
      final firstResult = service.allocate(
        payment: firstPayment,
        openEntries: [entry],
      );

      final outstandingEntries = resolveOutstandingEntriesFromAllocations(
        entries: [entry],
        allocations: firstResult.allocations,
      );

      expect(outstandingEntries, hasLength(1));
      expect(outstandingEntries.single.amount, closeTo(300, 0.001));
      expect(outstandingEntries.single.amountUsd, closeTo(300, 0.001));
      expect(outstandingEntries.single.status, EntryStatus.partial);

      final secondPayment = _makePayment(
        amount: 500,
        currency: 'USD',
        rate: 20,
        direction: PaymentDirection.sent,
      ).copyWith(id: 'pay-2');

      final secondResult = service.allocate(
        payment: secondPayment,
        openEntries: outstandingEntries,
      );

      expect(secondResult.updatedEntries, hasLength(1));
      expect(secondResult.updatedEntries.single.status, EntryStatus.closed);
      expect(secondResult.newCreditBalance, isNotNull);
      expect(
        secondResult.newCreditBalance!.remainingAmount,
        closeTo(200, 0.001),
      );
      expect(secondResult.newCreditBalance!.currency, 'USD');
    },
  );

  // ---------------------------------------------------------------------------
  // Scenario 5 — Cross-currency: USD payment, TMT entries
  // ---------------------------------------------------------------------------
  test('Scenario 5: Cross-currency USD payment applied to TMT entry', () {
    final payment = _makePayment(
      amount: 100,
      currency: 'USD',
      rate: 3.5,
      direction: PaymentDirection.received,
    );
    final entryA = _makeEntry(
      id: 'entry-a',
      amount: 350,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
    );

    final result = service.allocate(payment: payment, openEntries: [entryA]);

    expect(result.allocations.length, 1);
    expect(result.updatedEntries.length, 1);
    expect(result.newCreditBalance, isNull);

    final alloc = result.allocations.first;
    expect(alloc.entryId, 'entry-a');
    expect(alloc.appliedAmountEntryCurrency, closeTo(350, 0.001)); // TMT
    expect(alloc.appliedAmountTmt, closeTo(350, 0.001));
    expect(alloc.appliedAmountUsd, closeTo(100, 0.001));
    expect(alloc.appliedRate, closeTo(3.5, 0.001));

    final updatedEntry = result.updatedEntries.first;
    expect(updatedEntry.status, EntryStatus.closed);
  });

  // ---------------------------------------------------------------------------
  // Scenario 6 — Currency preference sorting
  // ---------------------------------------------------------------------------
  test(
      'Scenario 6: Currency preference sorting — TMT payment prefers TMT entries',
      () {
    final payment = _makePayment(
      amount: 200,
      currency: 'TMT',
      rate: 3.5,
      direction: PaymentDirection.received,
    );
    // Entry A: USD, oldest
    final entryA = _makeEntry(
      id: 'entry-a',
      amount: 100,
      currency: 'USD',
      rate: 3.5,
      entryType: EntryType.receivable,
      entryDate: DateTime(2024, 1, 1),
    );
    // Entry B: TMT, newest
    final entryB = _makeEntry(
      id: 'entry-b',
      amount: 150,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
      entryDate: DateTime(2024, 6, 1),
    );
    // Entry C: TMT, oldest
    final entryC = _makeEntry(
      id: 'entry-c',
      amount: 100,
      currency: 'TMT',
      rate: 3.5,
      entryType: EntryType.receivable,
      entryDate: DateTime(2023, 12, 1),
    );

    final result = service.allocate(
      payment: payment,
      openEntries: [entryA, entryB, entryC],
    );

    // Only C and B are allocated (TMT first), A is not touched
    final allocatedEntryIds = result.allocations.map((a) => a.entryId).toSet();
    expect(allocatedEntryIds.contains('entry-a'), isFalse);
    expect(allocatedEntryIds.contains('entry-c'), isTrue);
    expect(allocatedEntryIds.contains('entry-b'), isTrue);

    // Entry C (100 TMT) → closed
    final updatedC = result.updatedEntries.firstWhere((e) => e.id == 'entry-c');
    expect(updatedC.status, EntryStatus.closed);
    final allocC = result.allocations.firstWhere((a) => a.entryId == 'entry-c');
    expect(allocC.appliedAmountEntryCurrency, closeTo(100, 0.001));

    // Entry B: 100 TMT applied (remaining after C), becomes partial
    final updatedB = result.updatedEntries.firstWhere((e) => e.id == 'entry-b');
    expect(updatedB.status, EntryStatus.partial);
    final allocB = result.allocations.firstWhere((a) => a.entryId == 'entry-b');
    expect(allocB.appliedAmountEntryCurrency, closeTo(100, 0.001));

    // Entry A untouched — not in updatedEntries
    final updatedAList =
        result.updatedEntries.where((e) => e.id == 'entry-a').toList();
    expect(updatedAList, isEmpty);

    expect(result.newCreditBalance, isNull);
  });

  test('dueCash entry allocates like an ordinary due entry', () {
    final payment = _makePayment(
      amount: 400,
      currency: 'TMT',
      rate: 1,
      direction: PaymentDirection.received,
    );
    final loan = _makeEntry(
      id: 'loan',
      amount: 1000,
      currency: 'TMT',
      rate: 1,
      entryType: EntryType.receivable,
      settlementType: SettlementType.dueCash,
    );

    final result = service.allocate(payment: payment, openEntries: [loan]);

    expect(result.allocations.single.entryId, 'loan');
    expect(result.allocations.single.appliedAmountEntryCurrency, 400);
    expect(result.updatedEntries.single.status, EntryStatus.partial);
    expect(result.updatedEntries.single.amount, 1000);
    expect(result.newCreditBalance, isNull);
  });

  // ---------------------------------------------------------------------------
  // Scenario 7 — Empty entries list → entire payment becomes credit balance
  // ---------------------------------------------------------------------------
  test('Scenario 7: Empty entries list creates credit balance for full payment',
      () {
    final payment = _makePayment(
      amount: 500,
      currency: 'TMT',
      rate: 3.5,
      direction: PaymentDirection.received,
    );

    final result = service.allocate(payment: payment, openEntries: []);

    expect(result.allocations, isEmpty);
    expect(result.updatedEntries, isEmpty);
    expect(result.newCreditBalance, isNotNull);

    final credit = result.newCreditBalance!;
    expect(credit.currency, 'TMT');
    expect(credit.originalAmount, closeTo(500, 0.001));
    expect(credit.remainingAmount, closeTo(500, 0.001));
    expect(credit.amountTmt, closeTo(500, 0.001));
    expect(credit.amountUsd, equals(143));
    expect(credit.creditType, CreditBalanceType.overpayment);
    expect(credit.status, CreditBalanceStatus.open);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_type.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';

CreditBalance _makeCredit({
  required String sourcePaymentId,
  required int remainingAmount,
  String currency = 'USD',
}) {
  final now = DateTime.now();
  return CreditBalance(
    id: 'credit-$sourcePaymentId',
    contactId: 'contact-1',
    sourcePaymentId: sourcePaymentId,
    currency: currency,
    rate: 20,
    originalAmount: remainingAmount,
    remainingAmount: remainingAmount,
    amountTmt: currency == 'TMT' ? remainingAmount : (remainingAmount * 20).round(),
    amountUsd: currency == 'USD' ? remainingAmount : (remainingAmount / 20).round(),
    creditType: CreditBalanceType.overpayment,
    status: CreditBalanceStatus.open,
    createdAt: now,
    updatedAt: now,
  );
}

CreditBalanceRow _makeCreditRow({
  required String id,
  required String sourcePaymentId,
  required int remainingAmount,
  String currency = 'USD',
}) {
  final now = DateTime.now();
  return CreditBalanceRow(
    id: id,
    contactId: 'contact-1',
    sourcePaymentId: sourcePaymentId,
    currency: currency,
    rate: 20,
    originalAmount: remainingAmount,
    remainingAmount: remainingAmount,
    amountTmt: currency == 'TMT' ? remainingAmount : (remainingAmount * 20).round(),
    amountUsd: currency == 'USD' ? remainingAmount : (remainingAmount / 20).round(),
    creditType: CreditBalanceType.overpayment.name,
    status: CreditBalanceStatus.open.name,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('summarizeCreditBalances routes received advances to payable', () {
    final breakdown = summarizeCreditBalances(
      credits: [
        _makeCredit(sourcePaymentId: 'p-received', remainingAmount: 200),
        _makeCredit(sourcePaymentId: 'p-sent', remainingAmount: 50),
      ],
      paymentDirectionBySourcePaymentId: const {
        'p-received': PaymentDirection.received,
        'p-sent': PaymentDirection.sent,
      },
      displayCurrency: 'USD',
    );

    expect(breakdown.receivable, closeTo(50, 0.001));
    expect(breakdown.payable, closeTo(200, 0.001));
  });

  test('summarizeCreditBalanceRows routes received advances to payable', () {
    final breakdown = summarizeCreditBalanceRows(
      credits: [
        _makeCreditRow(
          id: 'row-1',
          sourcePaymentId: 'p-received',
          remainingAmount: 200,
        ),
        _makeCreditRow(
          id: 'row-2',
          sourcePaymentId: 'p-sent',
          remainingAmount: 50,
        ),
      ],
      paymentDirectionBySourcePaymentId: const {
        'p-received': PaymentDirection.received,
        'p-sent': PaymentDirection.sent,
      },
      displayCurrency: 'USD',
    );

    expect(breakdown.receivable, closeTo(50, 0.001));
    expect(breakdown.payable, closeTo(200, 0.001));
  });

  group('resolveOutstandingEntry — cash settlement', () {
    Entry entry({
      required SettlementType settlementType,
      EntryStatus status = EntryStatus.open,
      int amount = 1000,
    }) {
      final now = DateTime(2026, 1, 1);
      return Entry(
        id: 'e1',
        contactId: 'c1',
        entryType: EntryType.receivable,
        amount: amount,
        currency: 'TMT',
        rate: 20,
        amountTmt: amount,
        amountUsd: (amount / 20).round(),
        settlementType: settlementType,
        entryDate: now,
        status: status,
        createdAt: now,
        updatedAt: now,
      );
    }

    test('a cash entry is settled on the spot: closed, nothing outstanding', () {
      final resolved = resolveOutstandingEntry(
        entry(settlementType: SettlementType.cash),
        EntryAllocationTotals.zero,
      );
      expect(resolved.status, EntryStatus.closed);
      expect(resolved.amount, 0);
      expect(resolved.amountTmt, 0);
      expect(resolved.amountUsd, 0);
    });

    test('a due entry stays open and fully outstanding', () {
      final resolved = resolveOutstandingEntry(
        entry(settlementType: SettlementType.due),
        EntryAllocationTotals.zero,
      );
      expect(resolved.status, EntryStatus.open);
      expect(resolved.amount, 1000);
    });

    test('a dueCash entry remains an outstanding debt (not auto-closed)', () {
      final resolved = resolveOutstandingEntry(
        entry(settlementType: SettlementType.dueCash),
        EntryAllocationTotals.zero,
      );
      expect(resolved.status, EntryStatus.open);
      expect(resolved.amount, 1000);
    });
  });
}

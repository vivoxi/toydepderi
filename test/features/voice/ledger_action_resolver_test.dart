import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/voice/domain/ledger_action_resolver.dart';

void main() {
  group('LedgerActionResolver.resolve', () {
    // ── Money IN (received from the contact) ──────────────────────────────
    test('flow in + contact owes me -> payment received (settles their debt)',
        () {
      final r = LedgerActionResolver.resolve(
        flow: 'in',
        entryTypeHint: null,
        outstandingReceivable: 100000,
        outstandingPayable: 0,
      );
      expect(r.kind, LedgerActionKind.paymentReceived);
      expect(r.isPayment, isTrue);
      expect(r.paymentDirection, PaymentDirection.received);
      expect(r.entryType, isNull);
    });

    test('flow in + contact owes nothing -> new payable (I borrowed)', () {
      final r = LedgerActionResolver.resolve(
        flow: 'in',
        entryTypeHint: null,
        outstandingReceivable: 0,
        outstandingPayable: 0,
      );
      expect(r.kind, LedgerActionKind.newPayable);
      expect(r.isEntry, isTrue);
      expect(r.entryType, EntryType.payable);
      expect(r.paymentDirection, isNull);
    });

    // ── Money OUT (given to the contact) ──────────────────────────────────
    test('flow out + I owe the contact -> payment sent (pays my debt down)',
        () {
      final r = LedgerActionResolver.resolve(
        flow: 'out',
        entryTypeHint: null,
        outstandingReceivable: 0,
        outstandingPayable: 100000,
      );
      expect(r.kind, LedgerActionKind.paymentSent);
      expect(r.paymentDirection, PaymentDirection.sent);
    });

    test('flow out + I owe nothing -> new receivable (I lent)', () {
      final r = LedgerActionResolver.resolve(
        flow: 'out',
        entryTypeHint: null,
        outstandingReceivable: 0,
        outstandingPayable: 0,
      );
      expect(r.kind, LedgerActionKind.newReceivable);
      expect(r.entryType, EntryType.receivable);
    });

    // ── The motivating example: "Amandan 1000 manat aldym" (flow in) ──────
    test('"received from Aman" settles when Aman owes me, else new payable', () {
      final settles = LedgerActionResolver.resolve(
        flow: 'in',
        entryTypeHint: 'payable',
        outstandingReceivable: 60000,
        outstandingPayable: 0,
      );
      expect(settles.kind, LedgerActionKind.paymentReceived);

      final borrows = LedgerActionResolver.resolve(
        flow: 'in',
        entryTypeHint: 'payable',
        outstandingReceivable: 0,
        outstandingPayable: 0,
      );
      expect(borrows.kind, LedgerActionKind.newPayable);
    });

    // ── Fallback: flow null, derive from entry_type hint ──────────────────
    test('null flow + receivable hint behaves like flow out', () {
      final r = LedgerActionResolver.resolve(
        flow: null,
        entryTypeHint: 'receivable',
        outstandingReceivable: 0,
        outstandingPayable: 50000,
      );
      // receivable hint => flow out => I owe them => payment sent.
      expect(r.kind, LedgerActionKind.paymentSent);
    });

    test('null flow + payable hint behaves like flow in', () {
      final r = LedgerActionResolver.resolve(
        flow: null,
        entryTypeHint: 'payable',
        outstandingReceivable: 50000,
        outstandingPayable: 0,
      );
      // payable hint => flow in => they owe me => payment received.
      expect(r.kind, LedgerActionKind.paymentReceived);
    });

    test('no flow and no hint defaults to a new receivable', () {
      final r = LedgerActionResolver.resolve(
        flow: null,
        entryTypeHint: null,
        outstandingReceivable: 0,
        outstandingPayable: 0,
      );
      expect(r.kind, LedgerActionKind.newReceivable);
    });

    test('garbage flow value falls back to entry-type derivation', () {
      final r = LedgerActionResolver.resolve(
        flow: 'sideways',
        entryTypeHint: 'payable',
        outstandingReceivable: 0,
        outstandingPayable: 0,
      );
      expect(r.kind, LedgerActionKind.newPayable);
    });

    // ── Contact who is BOTH: receivable wins for incoming money ───────────
    test('flow in + both balances -> payment received (reduces what they owe)',
        () {
      final r = LedgerActionResolver.resolve(
        flow: 'in',
        entryTypeHint: null,
        outstandingReceivable: 60000,
        outstandingPayable: 30000,
      );
      expect(r.kind, LedgerActionKind.paymentReceived);
    });
  });
}

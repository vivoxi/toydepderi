import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';

/// What a parsed money movement actually means once the contact's balance is
/// known. The parser can only report the money DIRECTION (`flow`); whether that
/// flow CREATES a debt or SETTLES an existing one depends on whether the
/// contact already owes (or is owed).
enum LedgerActionKind { paymentReceived, paymentSent, newReceivable, newPayable }

class ResolvedLedgerAction {
  final LedgerActionKind kind;

  const ResolvedLedgerAction(this.kind);

  bool get isPayment =>
      kind == LedgerActionKind.paymentReceived ||
      kind == LedgerActionKind.paymentSent;

  bool get isEntry => !isPayment;

  /// The entry type when this action creates a new debt, else null.
  EntryType? get entryType => switch (kind) {
        LedgerActionKind.newReceivable => EntryType.receivable,
        LedgerActionKind.newPayable => EntryType.payable,
        _ => null,
      };

  /// The payment direction when this action settles a debt, else null.
  PaymentDirection? get paymentDirection => switch (kind) {
        LedgerActionKind.paymentReceived => PaymentDirection.received,
        LedgerActionKind.paymentSent => PaymentDirection.sent,
        _ => null,
      };
}

/// Decides whether a parsed money movement is a new debt or a payment that
/// settles an existing one, given the contact's current balance.
///
/// The rule is symmetric:
/// - money came IN  -> settles a receivable if they owe us, else a new payable.
/// - money went OUT -> settles a payable if we owe them, else a new receivable.
class LedgerActionResolver {
  const LedgerActionResolver._();

  /// [flow] — money direction the parser reported: `'in'` or `'out'`. When
  /// null/unrecognised it is derived from [entryTypeHint]
  /// (receivable => out, payable => in).
  ///
  /// [outstandingReceivable]/[outstandingPayable] — the contact's current open
  /// balances in any consistent unit; only whether they are > 0 matters.
  static ResolvedLedgerAction resolve({
    required String? flow,
    required String? entryTypeHint,
    required int outstandingReceivable,
    required int outstandingPayable,
  }) {
    final effectiveFlow = effectiveFlowFor(flow: flow, entryTypeHint: entryTypeHint);

    switch (effectiveFlow) {
      case 'in':
        return ResolvedLedgerAction(outstandingReceivable > 0
            ? LedgerActionKind.paymentReceived
            : LedgerActionKind.newPayable);
      case 'out':
        return ResolvedLedgerAction(outstandingPayable > 0
            ? LedgerActionKind.paymentSent
            : LedgerActionKind.newReceivable);
      default:
        // No usable flow signal — fall back to the parser's entry-type guess,
        // defaulting to a new receivable.
        return ResolvedLedgerAction(entryTypeHint == 'payable'
            ? LedgerActionKind.newPayable
            : LedgerActionKind.newReceivable);
    }
  }

  /// Normalised money direction (`'in'` / `'out'` / null), deriving from
  /// [entryTypeHint] when [flow] is missing or unrecognised.
  static String? effectiveFlowFor({
    required String? flow,
    required String? entryTypeHint,
  }) {
    final f = flow?.trim().toLowerCase();
    if (f == 'in' || f == 'out') return f;
    return switch (entryTypeHint) {
      'receivable' => 'out', // value went out to them; they owe us
      'payable' => 'in', // value came in from them; we owe them
      _ => null,
    };
  }
}

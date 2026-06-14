import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';

/// What a single statement row represents.
enum StatementEventKind {
  receivableEntry,
  payableEntry,
  paymentReceived,
  paymentSent,
}

/// One row of a per-contact statement: an entry or a payment, annotated with the
/// running net balance *after* that event (chronologically).
///
/// [runningBalance] is signed in the display currency from the user's point of
/// view: positive → the contact owes you (algy); negative → you owe them
/// (bergi). Because it is built from the same stored snapshot amounts
/// (`amountTmt`/`amountUsd`) that drive the contact totals, the most-recent
/// row's running balance reconciles exactly with the contact's net headline.
class StatementEvent {
  final String id;
  final StatementEventKind kind;
  final DateTime date;

  /// Magnitude of this event in the display currency (always non-negative).
  final int amount;

  /// Signed net balance after this event, in the display currency.
  final int runningBalance;

  final Entry? entry;
  final Payment? payment;

  const StatementEvent({
    required this.id,
    required this.kind,
    required this.date,
    required this.amount,
    required this.runningBalance,
    this.entry,
    this.payment,
  });

  bool get isEntry => entry != null;
}

int _displayAmount(int amountTmt, int amountUsd, String displayCurrency) =>
    displayCurrency == 'USD' ? amountUsd : amountTmt;

/// Builds a chronological per-contact statement with a running balance on each
/// row. Output is ordered oldest-first, like a paper ledger.
///
/// Sign convention for the effect of each event on the net balance:
///   receivable entry   → +amount  (they owe you more)
///   payable entry      → −amount  (you owe them more)
///   cash entry         → 0        (already settled; row still shows amount)
///   payment received   → −amount  (they paid you; they owe you less)
///   payment sent       → +amount  (you paid them; you owe them less)
List<StatementEvent> buildContactStatement({
  required List<Entry> entries,
  required List<Payment> payments,
  required String displayCurrency,
}) {
  // Build a unified, oldest-first list. Same-day rows use their creation time,
  // then source class/id as deterministic fallbacks for imported legacy data.
  final pending = <_PendingEvent>[
    ...entries.map(
      (e) => _PendingEvent(
        date: e.entryDate,
        createdAt: e.createdAt,
        id: e.id,
        sortClass: 0,
        kind: e.entryType == EntryType.receivable
            ? StatementEventKind.receivableEntry
            : StatementEventKind.payableEntry,
        amount: _displayAmount(e.amountTmt, e.amountUsd, displayCurrency),
        entry: e,
      ),
    ),
    ...payments.map(
      (p) => _PendingEvent(
        date: p.paymentDate,
        createdAt: p.createdAt,
        id: p.id,
        sortClass: 1,
        kind: p.direction == PaymentDirection.received
            ? StatementEventKind.paymentReceived
            : StatementEventKind.paymentSent,
        amount: _displayAmount(p.amountTmt, p.amountUsd, displayCurrency),
        payment: p,
      ),
    ),
  ]..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      final byCreatedAt = a.createdAt.compareTo(b.createdAt);
      if (byCreatedAt != 0) return byCreatedAt;
      final byClass = a.sortClass.compareTo(b.sortClass);
      if (byClass != 0) return byClass;
      return a.id.compareTo(b.id);
    });

  var running = 0;
  final result = <StatementEvent>[];
  for (final ev in pending) {
    final delta = ev.entry?.settlementType == SettlementType.cash
        ? 0
        : switch (ev.kind) {
            StatementEventKind.receivableEntry => ev.amount,
            StatementEventKind.payableEntry => -ev.amount,
            StatementEventKind.paymentReceived => -ev.amount,
            StatementEventKind.paymentSent => ev.amount,
          };
    running += delta;
    result.add(
      StatementEvent(
        id: ev.entry?.id ?? ev.payment!.id,
        kind: ev.kind,
        date: ev.date,
        amount: ev.amount,
        runningBalance: running,
        entry: ev.entry,
        payment: ev.payment,
      ),
    );
  }

  return result;
}

class _PendingEvent {
  final String id;
  final DateTime date;
  final DateTime createdAt;
  final int sortClass;
  final StatementEventKind kind;
  final int amount;
  final Entry? entry;
  final Payment? payment;

  _PendingEvent({
    required this.id,
    required this.date,
    required this.createdAt,
    required this.sortClass,
    required this.kind,
    required this.amount,
    this.entry,
    this.payment,
  });
}

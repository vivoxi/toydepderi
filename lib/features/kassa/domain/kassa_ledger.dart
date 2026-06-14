import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

/// What a single kassa (cash book) row comes from.
enum KassaSourceKind {
  entryIn, // cash-settled receivable
  entryOut, // cash-settled payable
  dueCashOut, // money lent to a contact; debt remains open
  dueCashIn, // money borrowed from a contact; debt remains open
  paymentIn, // cash payment received from a contact
  paymentOut, // cash payment sent to a contact
  expenseOut, // expense paid from cash
  adjustmentIn, // manual cash-in (owner deposit, walk-in cash sale)
  adjustmentOut, // manual cash-out (owner withdrawal, correction)
}

/// One movement in the cash book, annotated with the running cash balance after
/// it (chronologically). All amounts are TMT cents.
class KassaEvent {
  final String id;
  final KassaSourceKind kind;
  final DateTime date;

  /// Signed effect on the cash balance: cash-in is positive, cash-out negative.
  final int signedAmountTmt;

  /// Cash balance after this event, in TMT cents.
  final int runningBalanceTmt;

  final String? note;

  /// Name of the contact behind this movement, when it came from an entry or a
  /// payment. Null for adjustments and expenses (which have no counterparty).
  final String? contactName;

  const KassaEvent({
    required this.id,
    required this.kind,
    required this.date,
    required this.signedAmountTmt,
    required this.runningBalanceTmt,
    this.note,
    this.contactName,
  });
}

/// A derived cash book over a (sorted) set of movements.
class KassaLedger {
  final int openingBalanceTmt;

  /// Oldest-first, for chronological display.
  final List<KassaEvent> events;
  final int totalInTmt;
  final int totalOutTmt;
  final int closingBalanceTmt;

  const KassaLedger({
    required this.openingBalanceTmt,
    required this.events,
    required this.totalInTmt,
    required this.totalOutTmt,
    required this.closingBalanceTmt,
  });

  static const empty = KassaLedger(
    openingBalanceTmt: 0,
    events: [],
    totalInTmt: 0,
    totalOutTmt: 0,
    closingBalanceTmt: 0,
  );
}

/// Builds the cash book by **deriving** movements from existing records — there
/// is no separate "cash transaction" table. Sources, all in TMT cents:
///
///   - cash-settled entries (receivable → in, payable → out);
///   - due-cash entries (receivable loan → out, payable loan → in);
///   - payments settled in cash (received → in, sent → out);
///   - expenses paid from cash (out);
///   - manual cash adjustments (in/out).
///
/// Soft-deleted rows (`isDeleted`) are excluded. Opening balance seeds the
/// running balance. [from]/[to] (inclusive) optionally restrict the window;
/// movements before [from] are carried forward into the displayed running
/// balance, while period totals only include displayed movements.
KassaLedger buildKassaLedger({
  required int openingCashTmt,
  List<Entry> entries = const [],
  required List<Payment> payments,
  required List<Expense> expenses,
  required List<CashAdjustmentRow> adjustments,
  Map<String, String> contactNames = const {},
  DateTime? from,
  DateTime? to,
}) {
  bool isAfterWindow(DateTime date) => to != null && date.isAfter(to);

  bool isBeforeWindow(DateTime date) => from != null && date.isBefore(from);

  // TODO(kassa): the schema has no cash/bank split for `mixed` payments, so a
  // mixed-method payment is counted fully as cash. Revisit if a split lands.
  bool isCashMethod(PaymentMethod m) =>
      m == PaymentMethod.cash || m == PaymentMethod.mixed;

  final pending = <_PendingKassa>[];

  // TODO(kassa): the schema has no cash/due split for `mixed` entries, so a
  // mixed-settlement entry is counted fully as cash. Revisit if a split lands.
  for (final entry in entries) {
    if (entry.isDeleted || isAfterWindow(entry.entryDate)) continue;
    if (entry.settlementType != SettlementType.cash &&
        entry.settlementType != SettlementType.mixed &&
        entry.settlementType != SettlementType.dueCash) {
      continue;
    }
    final isIn = entry.entryType == EntryType.receivable;
    final isDueCash = entry.settlementType == SettlementType.dueCash;
    final signed = isDueCash
        ? (isIn ? -entry.amountTmt : entry.amountTmt)
        : (isIn ? entry.amountTmt : -entry.amountTmt);
    pending.add(_PendingKassa(
      id: entry.id,
      date: entry.entryDate,
      createdAt: entry.createdAt,
      kind: isDueCash
          ? (isIn ? KassaSourceKind.dueCashOut : KassaSourceKind.dueCashIn)
          : (isIn ? KassaSourceKind.entryIn : KassaSourceKind.entryOut),
      signed: signed,
      note: entry.note,
      contactName: contactNames[entry.contactId],
    ));
  }

  for (final p in payments) {
    if (p.isDeleted || !isCashMethod(p.method)) continue;
    if (isAfterWindow(p.paymentDate)) continue;
    final isIn = p.direction == PaymentDirection.received;
    pending.add(_PendingKassa(
      id: p.id,
      date: p.paymentDate,
      createdAt: p.createdAt,
      kind: isIn ? KassaSourceKind.paymentIn : KassaSourceKind.paymentOut,
      signed: isIn ? p.amountTmt : -p.amountTmt,
      note: p.note,
      contactName: contactNames[p.contactId],
    ));
  }

  for (final e in expenses) {
    if (e.isDeleted || !e.paidFromCash) continue;
    if (isAfterWindow(e.expenseDate)) continue;
    pending.add(_PendingKassa(
      id: e.id,
      date: e.expenseDate,
      createdAt: e.createdAt,
      kind: KassaSourceKind.expenseOut,
      signed: -e.amountTmt,
      note: e.note,
    ));
  }

  for (final a in adjustments) {
    if (a.isDeleted) continue;
    if (isAfterWindow(a.adjustmentDate)) continue;
    final isIn = a.direction == 'in';
    pending.add(_PendingKassa(
      id: a.id,
      date: a.adjustmentDate,
      createdAt: a.createdAt,
      kind: isIn ? KassaSourceKind.adjustmentIn : KassaSourceKind.adjustmentOut,
      signed: isIn ? a.amountTmt : -a.amountTmt,
      note: a.note,
    ));
  }

  pending.sort((x, y) {
    final byDate = x.date.compareTo(y.date);
    if (byDate != 0) return byDate;
    final byCreatedAt = x.createdAt.compareTo(y.createdAt);
    if (byCreatedAt != 0) return byCreatedAt;
    final byKind = x.kind.index.compareTo(y.kind.index);
    if (byKind != 0) return byKind;
    return x.id.compareTo(y.id);
  });

  var running = openingCashTmt;
  var totalIn = 0;
  var totalOut = 0;
  final events = <KassaEvent>[];
  for (final m in pending) {
    running += m.signed;
    if (isBeforeWindow(m.date)) continue;
    if (m.signed >= 0) {
      totalIn += m.signed;
    } else {
      totalOut += -m.signed;
    }
    events.add(KassaEvent(
      id: m.id,
      kind: m.kind,
      date: m.date,
      signedAmountTmt: m.signed,
      runningBalanceTmt: running,
      note: m.note,
      contactName: m.contactName,
    ));
  }

  return KassaLedger(
    openingBalanceTmt: openingCashTmt,
    events: events,
    totalInTmt: totalIn,
    totalOutTmt: totalOut,
    closingBalanceTmt: running,
  );
}

class _PendingKassa {
  final String id;
  final DateTime date;
  final DateTime createdAt;
  final KassaSourceKind kind;
  final int signed;
  final String? note;
  final String? contactName;

  _PendingKassa({
    required this.id,
    required this.date,
    required this.createdAt,
    required this.kind,
    required this.signed,
    this.note,
    this.contactName,
  });
}

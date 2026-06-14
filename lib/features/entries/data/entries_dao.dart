import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/data/entry_mapper.dart';
import 'package:toy_depderi/features/entries/data/entries_repository.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/data/payment_mapper.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';

part 'entries_dao.g.dart';

@DriftAccessor(tables: [Entries])
class EntriesDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$EntriesDaoImplMixin
    implements EntriesRepository {
  EntriesDaoImpl(super.db);

  @override
  Stream<List<Entry>> watchAll() {
    return (select(entries)
          ..where((e) => e.isDeleted.equals(false))
          ..orderBy([
            (e) =>
                OrderingTerm(expression: e.entryDate, mode: OrderingMode.desc)
          ]))
        .watch()
        .map((rows) => rows.map(entryRowToEntry).toList());
  }

  @override
  Stream<List<Entry>> watchByContact(String contactId) {
    return (select(entries)
          ..where(
            (e) => e.contactId.equals(contactId) & e.isDeleted.equals(false),
          )
          ..orderBy([
            (e) =>
                OrderingTerm(expression: e.entryDate, mode: OrderingMode.desc)
          ]))
        .watch()
        .map((rows) => rows.map(entryRowToEntry).toList());
  }

  @override
  Stream<List<Entry>> watchDeleted() {
    return (select(entries)..where((e) => e.isDeleted.equals(true)))
        .watch()
        .map((rows) => rows.map(entryRowToEntry).toList());
  }

  @override
  Stream<int> watchDashboardTotal({
    required EntryType entryType,
    required String displayCurrency,
  }) {
    final display = _normalizeDisplayCurrency(displayCurrency);
    final entryAmount = _entryDisplayAmountSql(display);
    final allocationAmount = _allocationDisplayAmountSql(display);
    final creditAmount = _creditDisplayAmountSql(display);
    final creditDirection = entryType == EntryType.receivable
        ? PaymentDirection.sent
        : PaymentDirection.received;

    return customSelect(
      '''
      SELECT CAST(COALESCE(SUM(total), 0) AS INTEGER) AS total
      FROM (
        SELECT MAX(
          $entryAmount - COALESCE(SUM($allocationAmount), 0),
          0
        ) AS total
        FROM entries e
        LEFT JOIN payment_allocations pa ON pa.entry_id = e.id
        WHERE e.is_deleted = 0
          AND e.contact_id IS NOT NULL
          AND e.entry_type = ?
          AND e.status IN ('open', 'partial')
        GROUP BY e.id

        UNION ALL

        SELECT $creditAmount AS total
        FROM credit_balances cb
        INNER JOIN payments p ON p.id = cb.source_payment_id
        WHERE cb.status = 'open'
          AND p.is_deleted = 0
          AND p.payment_direction = ?
      )
      ''',
      variables: [
        Variable.withString(entryType.name),
        Variable.withString(creditDirection.name),
      ],
      readsFrom: {
        entries,
        attachedDatabase.paymentAllocations,
        attachedDatabase.creditBalances,
        attachedDatabase.payments,
      },
    ).watchSingle().map((row) => row.read<int>('total'));
  }

  @override
  Stream<List<ContactBalanceTotals>> watchContactBalanceTotals(
    String displayCurrency,
  ) {
    final display = _normalizeDisplayCurrency(displayCurrency);
    final entryAmount = _entryDisplayAmountSql(display);
    final allocationAmount = _allocationDisplayAmountSql(display);
    final creditAmount = _creditDisplayAmountSql(display);

    return customSelect(
      '''
      SELECT
        contact_id,
        CAST(COALESCE(SUM(receivable), 0) AS INTEGER) AS receivable_total,
        CAST(COALESCE(SUM(payable), 0) AS INTEGER) AS payable_total
      FROM (
        SELECT
          e.contact_id,
          CASE
            WHEN e.entry_type = 'receivable' THEN MAX(
              $entryAmount - COALESCE(SUM($allocationAmount), 0),
              0
            )
            ELSE 0
          END AS receivable,
          CASE
            WHEN e.entry_type = 'payable' THEN MAX(
              $entryAmount - COALESCE(SUM($allocationAmount), 0),
              0
            )
            ELSE 0
          END AS payable
        FROM entries e
        LEFT JOIN payment_allocations pa ON pa.entry_id = e.id
        WHERE e.is_deleted = 0
          AND e.contact_id IS NOT NULL
          AND e.status IN ('open', 'partial')
        GROUP BY e.id

        UNION ALL

        SELECT
          cb.contact_id,
          CASE WHEN p.payment_direction = 'sent' THEN $creditAmount ELSE 0 END
            AS receivable,
          CASE WHEN p.payment_direction = 'received' THEN $creditAmount ELSE 0 END
            AS payable
        FROM credit_balances cb
        INNER JOIN payments p ON p.id = cb.source_payment_id
        WHERE cb.status = 'open'
          AND p.is_deleted = 0
      )
      GROUP BY contact_id
      HAVING receivable_total > 0 OR payable_total > 0
      ''',
      readsFrom: {
        entries,
        attachedDatabase.paymentAllocations,
        attachedDatabase.creditBalances,
        attachedDatabase.payments,
      },
    ).watch().map(
          (rows) => rows
              .map(
                (row) => ContactBalanceTotals(
                  contactId: row.read<String>('contact_id'),
                  receivable: row.read<int>('receivable_total'),
                  payable: row.read<int>('payable_total'),
                ),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<List<Entry>> getOpenByContact(String contactId) async {
    final rows = await (select(entries)
          ..where(
            (e) =>
                e.contactId.equals(contactId) &
                e.status
                    .isIn([EntryStatus.open.name, EntryStatus.partial.name]) &
                e.isDeleted.equals(false),
          ))
        .get();
    return rows.map(entryRowToEntry).toList();
  }

  @override
  Future<void> upsert(Entry entry) async {
    if (entry.contactId == null &&
        entry.settlementType != SettlementType.cash) {
      throw ArgumentError('Null-contact entries must be cash-settled.');
    }
    final existingRow = await (select(entries)
          ..where((e) => e.id.equals(entry.id)))
        .getSingleOrNull();
    if (existingRow == null) {
      await attachedDatabase.transaction(() async {
        await into(entries).insertOnConflictUpdate(_entryToCompanion(entry));
        final contactId = entry.contactId;
        if (contactId != null) {
          await _recomputeContactLedger(contactId);
        }
      });
      return;
    }

    final existingEntry = entryRowToEntry(existingRow);
    final affectedContactIds = <String>{
      if (existingEntry.contactId != null) existingEntry.contactId!,
      if (entry.contactId != null) entry.contactId!,
    };

    await attachedDatabase.transaction(() async {
      await into(entries).insertOnConflictUpdate(_entryToCompanion(entry));
      for (final contactId in affectedContactIds) {
        await _recomputeContactLedger(contactId);
      }
    });
  }

  @override
  Future<void> updateStatus(String id, EntryStatus status) async {
    final now = DateTime.now();
    await (update(entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(
        status: Value(status.name),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> softDelete(String id) async {
    final existingRow = await (select(entries)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
    if (existingRow == null) {
      return;
    }

    final now = DateTime.now();
    await attachedDatabase.transaction(() async {
      await (update(entries)..where((e) => e.id.equals(id))).write(
        EntriesCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(now),
          cascadeDeleted: const Value(false),
          updatedAt: Value(now),
        ),
      );
      if (existingRow.contactId != null) {
        await _recomputeContactLedger(existingRow.contactId!);
      }
    });
  }

  @override
  Future<void> restore(String id) async {
    final existingRow = await (select(entries)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
    if (existingRow == null) {
      return;
    }

    final now = DateTime.now();
    await attachedDatabase.transaction(() async {
      await (update(entries)..where((e) => e.id.equals(id))).write(
        EntriesCompanion(
          isDeleted: const Value(false),
          deletedAt: const Value(null),
          cascadeDeleted: const Value(false),
          updatedAt: Value(now),
        ),
      );
      if (existingRow.contactId != null) {
        await _recomputeContactLedger(existingRow.contactId!);
      }
    });
  }

  @override
  Future<void> permanentDelete(String id) async {
    await (delete(entries)..where((e) => e.id.equals(id))).go();
  }

  // ── Mapping helpers ────────────────────────────────────────────────────────

  EntriesCompanion _entryToCompanion(Entry entry) {
    return EntriesCompanion(
      id: Value(entry.id),
      contactId: Value(entry.contactId),
      entryType: Value(entry.entryType.name),
      amount: Value(entry.amount),
      currency: Value(entry.currency),
      rate: Value(entry.rate),
      amountTmt: Value(entry.amountTmt),
      amountUsd: Value(entry.amountUsd),
      settlementType: Value(entry.settlementType.name),
      entryDate: Value(entry.entryDate),
      dueDate: Value(entry.dueDate),
      note: Value(entry.note),
      status: Value(entry.status.name),
      isDeleted: const Value(false),
      deletedAt: const Value(null),
      createdAt: Value(entry.createdAt),
      updatedAt: Value(entry.updatedAt),
      localUpdatedAt: Value(DateTime.now()),
    );
  }

  Future<void> _recomputeContactLedger(String contactId) async {
    final entryRows = await (attachedDatabase.select(attachedDatabase.entries)
          ..where(
            (e) => e.contactId.equals(contactId) & e.isDeleted.equals(false),
          ))
        .get();
    final paymentRows =
        await (attachedDatabase.select(attachedDatabase.payments)
              ..where(
                (p) =>
                    p.contactId.equals(contactId) & p.isDeleted.equals(false),
              ))
            .get();

    final entryIds = entryRows.map((row) => row.id).toList(growable: false);
    final paymentIds = paymentRows.map((row) => row.id).toList(growable: false);

    if (paymentIds.isNotEmpty) {
      await (attachedDatabase.delete(attachedDatabase.paymentAllocations)
            ..where((pa) => pa.paymentId.isIn(paymentIds)))
          .go();
    }
    if (entryIds.isNotEmpty) {
      await (attachedDatabase.delete(attachedDatabase.paymentAllocations)
            ..where((pa) => pa.entryId.isIn(entryIds)))
          .go();
    }
    await (attachedDatabase.delete(attachedDatabase.creditBalances)
          ..where((cb) => cb.contactId.equals(contactId)))
        .go();

    final baseEntries = entryRows
        .map((row) => entryRowToEntry(row).copyWith(status: EntryStatus.open))
        .toList(growable: false);
    final payments =
        paymentRows.map(paymentRowToPayment).toList(growable: false)
          ..sort((a, b) {
            final byDate = a.paymentDate.compareTo(b.paymentDate);
            if (byDate != 0) {
              return byDate;
            }
            return a.createdAt.compareTo(b.createdAt);
          });

    final allocations = <PaymentAllocation>[];
    final creditBalances = <CreditBalance>[];

    for (final payment in payments) {
      final outstandingEntries = resolveOutstandingEntriesFromAllocations(
        entries: baseEntries,
        allocations: allocations,
      );
      final result = PaymentAllocationService().allocate(
        payment: payment,
        openEntries: outstandingEntries,
      );
      allocations.addAll(result.allocations);
      if (result.newCreditBalance != null) {
        creditBalances.add(result.newCreditBalance!);
      }
    }

    for (final allocation in allocations) {
      await attachedDatabase
          .into(attachedDatabase.paymentAllocations)
          .insertOnConflictUpdate(
            PaymentAllocationsCompanion(
              id: Value(allocation.id),
              paymentId: Value(allocation.paymentId),
              entryId: Value(allocation.entryId),
              appliedAmountEntryCurrency: Value(
                allocation.appliedAmountEntryCurrency,
              ),
              appliedAmountTmt: Value(allocation.appliedAmountTmt),
              appliedAmountUsd: Value(allocation.appliedAmountUsd),
              appliedRate: Value(allocation.appliedRate),
              createdAt: Value(allocation.createdAt),
            ),
          );
    }

    for (final credit in creditBalances) {
      await attachedDatabase
          .into(attachedDatabase.creditBalances)
          .insertOnConflictUpdate(
            CreditBalancesCompanion(
              id: Value(credit.id),
              contactId: Value(credit.contactId),
              sourcePaymentId: Value(credit.sourcePaymentId),
              currency: Value(credit.currency),
              rate: Value(credit.rate),
              originalAmount: Value(credit.originalAmount),
              remainingAmount: Value(credit.remainingAmount),
              amountTmt: Value(credit.amountTmt),
              amountUsd: Value(credit.amountUsd),
              creditType: Value(credit.creditType.name),
              status: Value(credit.status.name),
              createdAt: Value(credit.createdAt),
              updatedAt: Value(credit.updatedAt),
            ),
          );
    }

    final resolvedEntries = resolveOutstandingEntriesFromAllocations(
      entries: baseEntries,
      allocations: allocations,
      excludeClosed: false,
    );
    final resolvedById = {
      for (final entry in resolvedEntries) entry.id: entry,
    };
    final now = DateTime.now();

    for (final row in entryRows) {
      final resolved = resolvedById[row.id];
      await (update(entries)..where((e) => e.id.equals(row.id))).write(
        EntriesCompanion(
          status: Value((resolved ?? entryRowToEntry(row)).status.name),
          updatedAt: Value(now),
        ),
      );
    }
  }

  String _normalizeDisplayCurrency(String displayCurrency) {
    return displayCurrency == 'USD' ? 'USD' : 'TMT';
  }

  String _entryDisplayAmountSql(String displayCurrency) {
    return displayCurrency == 'USD' ? 'e.amount_usd' : 'e.amount_tmt';
  }

  String _allocationDisplayAmountSql(String displayCurrency) {
    return displayCurrency == 'USD'
        ? 'pa.applied_amount_usd'
        : 'pa.applied_amount_tmt';
  }

  String _creditDisplayAmountSql(String displayCurrency) {
    if (displayCurrency == 'USD') {
      return '''
        CASE
          WHEN cb.currency = 'USD' THEN cb.remaining_amount
          ELSE CAST(ROUND(cb.remaining_amount / cb.rate) AS INTEGER)
        END
      ''';
    }

    return '''
      CASE
        WHEN cb.currency = 'TMT' THEN cb.remaining_amount
        ELSE CAST(ROUND(cb.remaining_amount * cb.rate) AS INTEGER)
      END
    ''';
  }
}

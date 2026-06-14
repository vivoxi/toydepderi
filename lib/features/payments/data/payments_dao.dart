import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/data/entry_mapper.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/payments/data/payment_mapper.dart';
import 'package:toy_depderi/features/payments/data/payments_repository.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';

part 'payments_dao.g.dart';

@DriftAccessor(tables: [Payments, PaymentAllocations, Entries, CreditBalances])
class PaymentsDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$PaymentsDaoImplMixin
    implements PaymentsRepository {
  PaymentsDaoImpl(super.db);

  @override
  Future<void> savePaymentWithAllocations({
    required Payment payment,
    required List<PaymentAllocation> allocations,
    CreditBalance? newCreditBalance,
    required List<Entry> updatedEntries,
  }) async {
    await attachedDatabase.transaction(() async {
      // 1. Insert Payment
      await into(payments).insertOnConflictUpdate(_paymentToCompanion(payment));

      // 2. Insert each PaymentAllocation
      for (final allocation in allocations) {
        await into(paymentAllocations)
            .insertOnConflictUpdate(_allocationToCompanion(allocation));
      }

      // 3. Update each Entry's status
      for (final entry in updatedEntries) {
        await (update(entries)..where((e) => e.id.equals(entry.id))).write(
          EntriesCompanion(
            status: Value(entry.status.name),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }

      // 4. Insert CreditBalance if provided
      if (newCreditBalance != null) {
        await into(creditBalances).insertOnConflictUpdate(
            _creditBalanceToCompanion(newCreditBalance));
      }
    });
  }

  @override
  Future<void> updatePayment(Payment payment) async {
    final existingRow = await (select(payments)
          ..where((p) => p.id.equals(payment.id)))
        .getSingleOrNull();
    if (existingRow == null) {
      throw StateError('Payment not found: ${payment.id}');
    }

    final existingPayment = paymentRowToPayment(existingRow);
    if (!_coreFieldsChanged(existingPayment, payment)) {
      await into(payments).insertOnConflictUpdate(_paymentToCompanion(payment));
      return;
    }

    final creditRows = await (select(creditBalances)
          ..where((cb) => cb.sourcePaymentId.equals(payment.id)))
        .get();
    if (_hasConsumedCredits(creditRows)) {
      throw StateError('Payment has already-used credit balance.');
    }

    final existingAllocations = await (select(paymentAllocations)
          ..where((pa) => pa.paymentId.equals(payment.id)))
        .get();
    final openEntries = await _getOutstandingEntriesForContact(
      payment.contactId,
      excludingPaymentId: payment.id,
    );
    final allocationResult = PaymentAllocationService().allocate(
      payment: payment,
      openEntries: openEntries,
    );
    final affectedEntries = await _resolveAffectedEntries(
      excludingPaymentId: payment.id,
      oldAllocationEntryIds: existingAllocations.map((row) => row.entryId),
      newAllocations: allocationResult.allocations,
    );

    await attachedDatabase.transaction(() async {
      await into(payments).insertOnConflictUpdate(_paymentToCompanion(payment));
      await (delete(paymentAllocations)
            ..where((pa) => pa.paymentId.equals(payment.id)))
          .go();
      await (delete(creditBalances)
            ..where((cb) => cb.sourcePaymentId.equals(payment.id)))
          .go();

      for (final allocation in allocationResult.allocations) {
        await into(paymentAllocations)
            .insertOnConflictUpdate(_allocationToCompanion(allocation));
      }

      if (allocationResult.newCreditBalance != null) {
        await into(creditBalances).insertOnConflictUpdate(
          _creditBalanceToCompanion(allocationResult.newCreditBalance!),
        );
      }

      await _writeEntryStatuses(affectedEntries);
    });
  }

  @override
  Stream<List<Payment>> watchAll() {
    return (select(payments)
          ..where((p) => p.isDeleted.equals(false))
          ..orderBy([
            (p) => OrderingTerm(
                expression: p.paymentDate, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map(paymentRowToPayment).toList());
  }

  @override
  Stream<List<Payment>> watchByContact(String contactId) {
    return (select(payments)
          ..where(
            (p) => p.contactId.equals(contactId) & p.isDeleted.equals(false),
          )
          ..orderBy([
            (p) => OrderingTerm(
                expression: p.paymentDate, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map(paymentRowToPayment).toList());
  }

  @override
  Stream<List<Payment>> watchRecent(int limit) {
    return (select(payments)
          ..where((p) => p.isDeleted.equals(false))
          ..orderBy([
            (p) => OrderingTerm(
                expression: p.paymentDate, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .watch()
        .map((rows) => rows.map(paymentRowToPayment).toList());
  }

  @override
  Stream<List<Payment>> watchDeleted() {
    return (select(payments)..where((p) => p.isDeleted.equals(true)))
        .watch()
        .map((rows) => rows.map(paymentRowToPayment).toList());
  }

  @override
  Stream<int> watchActiveCount() {
    return (select(payments)..where((p) => p.isDeleted.equals(false)))
        .watch()
        .map((rows) => rows.length);
  }

  @override
  Future<void> softDelete(String id) async {
    final existingRow = await (select(payments)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    if (existingRow == null) {
      return;
    }

    final creditRows = await (select(creditBalances)
          ..where((cb) => cb.sourcePaymentId.equals(id)))
        .get();
    if (_hasConsumedCredits(creditRows)) {
      throw StateError('Payment has already-used credit balance.');
    }

    final existingAllocations = await (select(paymentAllocations)
          ..where((pa) => pa.paymentId.equals(id)))
        .get();
    final affectedEntries = await _resolveAffectedEntries(
      excludingPaymentId: id,
      oldAllocationEntryIds: existingAllocations.map((row) => row.entryId),
      newAllocations: const [],
    );
    final now = DateTime.now();

    await attachedDatabase.transaction(() async {
      await (delete(paymentAllocations)..where((pa) => pa.paymentId.equals(id)))
          .go();
      await (delete(creditBalances)
            ..where((cb) => cb.sourcePaymentId.equals(id)))
          .go();
      await _writeEntryStatuses(affectedEntries);
      await (update(payments)..where((p) => p.id.equals(id))).write(
        PaymentsCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(now),
          cascadeDeleted: const Value(false),
          updatedAt: Value(now),
        ),
      );
    });
  }

  @override
  Future<void> restore(String id) async {
    final existingRow = await (select(payments)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    if (existingRow == null) {
      return;
    }

    final now = DateTime.now();
    await attachedDatabase.transaction(() async {
      await (update(payments)..where((p) => p.id.equals(id))).write(
        PaymentsCompanion(
          isDeleted: const Value(false),
          deletedAt: const Value(null),
          cascadeDeleted: const Value(false),
          updatedAt: Value(now),
        ),
      );
      await _recomputeContactLedger(existingRow.contactId);
    });
  }

  @override
  Future<void> permanentDelete(String id) async {
    await (delete(payments)..where((p) => p.id.equals(id))).go();
  }

  // ── Mapping helpers ────────────────────────────────────────────────────────

  PaymentsCompanion _paymentToCompanion(Payment payment) {
    return PaymentsCompanion(
      id: Value(payment.id),
      contactId: Value(payment.contactId),
      paymentDirection: Value(payment.direction.name),
      amount: Value(payment.amount),
      currency: Value(payment.currency),
      rate: Value(payment.rate),
      amountTmt: Value(payment.amountTmt),
      amountUsd: Value(payment.amountUsd),
      method: Value(payment.method.name),
      paymentDate: Value(payment.paymentDate),
      note: Value(payment.note),
      isDeleted: const Value(false),
      deletedAt: const Value(null),
      createdAt: Value(payment.createdAt),
      updatedAt: Value(payment.updatedAt),
      localUpdatedAt: Value(DateTime.now()),
    );
  }

  PaymentAllocationsCompanion _allocationToCompanion(
    PaymentAllocation allocation,
  ) {
    return PaymentAllocationsCompanion(
      id: Value(allocation.id),
      paymentId: Value(allocation.paymentId),
      entryId: Value(allocation.entryId),
      appliedAmountEntryCurrency: Value(allocation.appliedAmountEntryCurrency),
      appliedAmountTmt: Value(allocation.appliedAmountTmt),
      appliedAmountUsd: Value(allocation.appliedAmountUsd),
      appliedRate: Value(allocation.appliedRate),
      createdAt: Value(allocation.createdAt),
    );
  }

  CreditBalancesCompanion _creditBalanceToCompanion(CreditBalance cb) {
    return CreditBalancesCompanion(
      id: Value(cb.id),
      contactId: Value(cb.contactId),
      sourcePaymentId: Value(cb.sourcePaymentId),
      currency: Value(cb.currency),
      rate: Value(cb.rate),
      originalAmount: Value(cb.originalAmount),
      remainingAmount: Value(cb.remainingAmount),
      amountTmt: Value(cb.amountTmt),
      amountUsd: Value(cb.amountUsd),
      creditType: Value(cb.creditType.name),
      status: Value(cb.status.name),
      createdAt: Value(cb.createdAt),
      updatedAt: Value(cb.updatedAt),
    );
  }

  bool _coreFieldsChanged(Payment existing, Payment updated) {
    return existing.contactId != updated.contactId ||
        existing.direction != updated.direction ||
        existing.currency != updated.currency ||
        existing.amount != updated.amount ||
        existing.rate != updated.rate;
  }

  bool _hasConsumedCredits(List<CreditBalanceRow> rows) {
    return rows.any(
      (row) =>
          row.status != CreditBalanceStatus.open.name ||
          row.originalAmount != row.remainingAmount,
    );
  }

  Future<List<Entry>> _getOutstandingEntriesForContact(
    String contactId, {
    String? excludingPaymentId,
  }) async {
    final entryRows = await (select(entries)
          ..where(
            (e) => e.contactId.equals(contactId) & e.isDeleted.equals(false),
          ))
        .get();
    if (entryRows.isEmpty) {
      return const [];
    }

    final entryIds = entryRows.map((row) => row.id).toList(growable: false);
    final allocationRows = await (select(paymentAllocations)
          ..where((pa) => pa.entryId.isIn(entryIds)))
        .get();
    final remainingAllocations = excludingPaymentId == null
        ? allocationRows
        : allocationRows
            .where((row) => row.paymentId != excludingPaymentId)
            .toList(growable: false);
    final baseEntries = entryRows
        .map((row) => entryRowToEntry(row).copyWith(status: EntryStatus.open))
        .toList(growable: false);

    return resolveOutstandingEntriesFromRows(
      entries: baseEntries,
      allocationRows: remainingAllocations,
    );
  }

  Future<List<Entry>> _resolveAffectedEntries({
    required String excludingPaymentId,
    required Iterable<String> oldAllocationEntryIds,
    required List<PaymentAllocation> newAllocations,
  }) async {
    final affectedEntryIds = {
      ...oldAllocationEntryIds,
      ...newAllocations.map((allocation) => allocation.entryId),
    }.toList(growable: false);
    if (affectedEntryIds.isEmpty) {
      return const [];
    }

    final entryRows = await (select(entries)
          ..where(
              (e) => e.id.isIn(affectedEntryIds) & e.isDeleted.equals(false)))
        .get();
    final remainingAllocationRows = await (select(paymentAllocations)
          ..where((pa) => pa.entryId.isIn(affectedEntryIds)))
        .get();
    final baseEntries = entryRows
        .map((row) => entryRowToEntry(row).copyWith(status: EntryStatus.open))
        .toList(growable: false);

    return resolveOutstandingEntriesFromRowsAndAllocations(
      entries: baseEntries,
      allocationRows: remainingAllocationRows
          .where((row) => row.paymentId != excludingPaymentId)
          .toList(growable: false),
      allocations: newAllocations,
      excludeClosed: false,
    );
  }

  Future<void> _writeEntryStatuses(List<Entry> entriesToUpdate) async {
    final now = DateTime.now();
    for (final entry in entriesToUpdate) {
      await (update(entries)..where((e) => e.id.equals(entry.id))).write(
        EntriesCompanion(
          status: Value(entry.status.name),
          updatedAt: Value(now),
        ),
      );
    }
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
    final contactPayments =
        paymentRows.map(paymentRowToPayment).toList(growable: false)
          ..sort((a, b) {
            final byDate = a.paymentDate.compareTo(b.paymentDate);
            if (byDate != 0) {
              return byDate;
            }
            return a.createdAt.compareTo(b.createdAt);
          });

    final allocations = <PaymentAllocation>[];
    final newCreditBalances = <CreditBalance>[];

    for (final payment in contactPayments) {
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
        newCreditBalances.add(result.newCreditBalance!);
      }
    }

    for (final allocation in allocations) {
      await attachedDatabase
          .into(attachedDatabase.paymentAllocations)
          .insertOnConflictUpdate(_allocationToCompanion(allocation));
    }

    for (final credit in newCreditBalances) {
      await attachedDatabase
          .into(attachedDatabase.creditBalances)
          .insertOnConflictUpdate(_creditBalanceToCompanion(credit));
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
}

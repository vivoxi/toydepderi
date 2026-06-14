import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/entries/data/entries_dao.dart';
import 'package:toy_depderi/features/payments/data/credit_balances_dao.dart';
import 'package:toy_depderi/features/payments/data/payments_dao.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Entry _makeEntry({
  required String id,
  required int amount,
  required EntryType entryType,
}) {
  final now = DateTime.now();
  return Entry(
    id: id,
    contactId: 'contact-1',
    entryType: entryType,
    amount: amount,
    currency: 'TMT',
    rate: 20,
    amountTmt: amount,
    amountUsd: (amount / 20).round(),
    settlementType: SettlementType.due,
    entryDate: DateTime(2026, 1, 1),
    status: EntryStatus.open,
    createdAt: now,
    updatedAt: now,
  );
}

Payment _makePayment({
  required String id,
  required int amount,
  PaymentMethod method = PaymentMethod.cash,
}) {
  final now = DateTime.now();
  return Payment(
    id: id,
    contactId: 'contact-1',
    direction: PaymentDirection.received,
    amount: amount,
    currency: 'TMT',
    rate: 20,
    amountTmt: amount,
    amountUsd: (amount / 20).round(),
    method: method,
    paymentDate: DateTime(2026, 1, 2),
    createdAt: now,
    updatedAt: now,
  );
}

EntriesCompanion _entryCompanion(Entry entry) {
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
    localUpdatedAt: Value(entry.updatedAt),
  );
}

Future<void> _seedAllocatedPayment({
  required AppDatabase db,
  required PaymentsDaoImpl dao,
  required Entry entry,
  required Payment payment,
}) async {
  final now = DateTime.now();
  await db.into(db.contacts).insertOnConflictUpdate(
        ContactsCompanion(
          id: const Value('contact-1'),
          name: const Value('Test Contact'),
          type: const Value('customer'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
  await db.into(db.entries).insertOnConflictUpdate(_entryCompanion(entry));
  final result = PaymentAllocationService()
      .allocate(payment: payment, openEntries: [entry]);
  await dao.savePaymentWithAllocations(
    payment: payment,
    allocations: result.allocations,
    updatedEntries: result.updatedEntries,
    newCreditBalance: result.newCreditBalance,
  );
}

void main() {
  group('PaymentsDaoImpl payment mutation flow', () {
    test('updatePayment recalculates allocations and closes the entry',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = PaymentsDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-1',
        amount: 1000,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-1', amount: 400);

      await _seedAllocatedPayment(
        db: db,
        dao: dao,
        entry: entry,
        payment: payment,
      );

      await dao.updatePayment(
        payment.copyWith(
          amount: 1000,
          amountTmt: 1000,
          amountUsd: 50,
          updatedAt: DateTime.now(),
        ),
      );

      final allocationRows = await db.select(db.paymentAllocations).get();
      final updatedEntryRow = await (db.select(db.entries)
            ..where((e) => e.id.equals(entry.id)))
          .getSingle();

      expect(allocationRows, hasLength(1));
      expect(
        allocationRows.single.appliedAmountEntryCurrency,
        closeTo(1000, 0.001),
      );
      expect(updatedEntryRow.status, EntryStatus.closed.name);
    });

    test('softDelete removes allocations and reopens affected entries',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = PaymentsDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-2',
        amount: 1000,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-2', amount: 400);

      await _seedAllocatedPayment(
        db: db,
        dao: dao,
        entry: entry,
        payment: payment,
      );

      await dao.softDelete(payment.id);

      final allocationRows = await db.select(db.paymentAllocations).get();
      final paymentRow = await (db.select(db.payments)
            ..where((p) => p.id.equals(payment.id)))
          .getSingle();
      final updatedEntryRow = await (db.select(db.entries)
            ..where((e) => e.id.equals(entry.id)))
          .getSingle();

      expect(allocationRows, isEmpty);
      expect(paymentRow.isDeleted, isTrue);
      expect(updatedEntryRow.status, EntryStatus.open.name);
    });

    test('softDelete throws when source credit has already been consumed',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = PaymentsDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-3',
        amount: 500,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-3', amount: 800);

      await _seedAllocatedPayment(
        db: db,
        dao: dao,
        entry: entry,
        payment: payment,
      );

      final creditRow = await db.select(db.creditBalances).getSingle();
      await (db.update(db.creditBalances)
            ..where((cb) => cb.id.equals(creditRow.id)))
          .write(
        const CreditBalancesCompanion(
          remainingAmount: Value(150),
        ),
      );

      await expectLater(
        () => dao.softDelete(payment.id),
        throwsA(isA<StateError>()),
      );
    });

    test(
        'credit application persists allocation so remaining balance is reduced',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final paymentsDao = PaymentsDaoImpl(db);
      final creditsDao = CreditBalancesDaoImpl(db);
      final originalEntry = _makeEntry(
        id: 'entry-4',
        amount: 100,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-4', amount: 300);

      await _seedAllocatedPayment(
        db: db,
        dao: paymentsDao,
        entry: originalEntry,
        payment: payment,
      );

      final secondEntry = _makeEntry(
        id: 'entry-5',
        amount: 250,
        entryType: EntryType.receivable,
      );
      await db
          .into(db.entries)
          .insertOnConflictUpdate(_entryCompanion(secondEntry));

      final credit = (await creditsDao.getOpenByContact('contact-1')).single;
      await creditsDao.applyToEntry(
        credit: credit,
        entry: secondEntry,
      );

      final allocationRows = await (db.select(db.paymentAllocations)
            ..where((row) => row.entryId.equals(secondEntry.id)))
          .get();
      final resolvedEntries = resolveOutstandingEntriesFromRows(
        entries: [secondEntry],
        allocationRows: allocationRows,
      );

      expect(allocationRows, hasLength(1));
      expect(
        allocationRows.single.appliedAmountEntryCurrency,
        closeTo(200, 0.001),
      );
      expect(resolvedEntries, hasLength(1));
      expect(resolvedEntries.single.amount, closeTo(50, 0.001));
      expect(resolvedEntries.single.status, EntryStatus.partial);
    });

    test('non-cash settlement methods persist and allocate against open debt',
        () async {
      for (final method in [PaymentMethod.goods, PaymentMethod.forgiven]) {
        final db = _memoryDb();
        try {
          final dao = PaymentsDaoImpl(db);
          final now = DateTime.now();
          final entry = _makeEntry(
            id: 'entry-${method.name}',
            amount: 1000,
            entryType: EntryType.receivable,
          );
          final payment = _makePayment(
            id: 'payment-${method.name}',
            amount: 300,
            method: method,
          );

          await db.into(db.contacts).insertOnConflictUpdate(
                ContactsCompanion(
                  id: const Value('contact-1'),
                  name: const Value('Test Contact'),
                  type: const Value('customer'),
                  createdAt: Value(now),
                  updatedAt: Value(now),
                  localUpdatedAt: Value(now),
                ),
              );
          await db.into(db.entries).insertOnConflictUpdate(
                _entryCompanion(entry),
              );

          final result = PaymentAllocationService()
              .allocate(payment: payment, openEntries: [entry]);
          await dao.savePaymentWithAllocations(
            payment: payment,
            allocations: result.allocations,
            updatedEntries: result.updatedEntries,
            newCreditBalance: result.newCreditBalance,
          );

          final paymentRow = await (db.select(db.payments)
                ..where((row) => row.id.equals(payment.id)))
              .getSingle();
          final allocationRows = await (db.select(db.paymentAllocations)
                ..where((row) => row.paymentId.equals(payment.id)))
              .get();
          final entryRow = await (db.select(db.entries)
                ..where((row) => row.id.equals(entry.id)))
              .getSingle();

          expect(paymentRow.method, method.name);
          expect(allocationRows, hasLength(1));
          expect(allocationRows.single.appliedAmountEntryCurrency, 300);
          expect(entryRow.status, EntryStatus.partial.name);
        } finally {
          await db.close();
        }
      }
    });

    test(
        'editing a closed entry recalculates it back to partial when amount increases',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final paymentsDao = PaymentsDaoImpl(db);
      final entriesDao = EntriesDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-6',
        amount: 200,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-6', amount: 200);

      await _seedAllocatedPayment(
        db: db,
        dao: paymentsDao,
        entry: entry,
        payment: payment,
      );

      await entriesDao.upsert(
        entry.copyWith(
          amount: 300,
          amountTmt: 300,
          amountUsd: 15,
          updatedAt: DateTime.now(),
        ),
      );

      final allocationRows = await (db.select(db.paymentAllocations)
            ..where((row) => row.entryId.equals(entry.id)))
          .get();
      final updatedEntryRow = await (db.select(db.entries)
            ..where((row) => row.id.equals(entry.id)))
          .getSingle();
      final credits = await db.select(db.creditBalances).get();

      expect(allocationRows, hasLength(1));
      expect(
        allocationRows.single.appliedAmountEntryCurrency,
        closeTo(200, 0.001),
      );
      expect(updatedEntryRow.status, EntryStatus.partial.name);
      expect(credits, isEmpty);
    });

    test('deleting a closed entry reopens payment amount as open credit',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final paymentsDao = PaymentsDaoImpl(db);
      final entriesDao = EntriesDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-7',
        amount: 200,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-7', amount: 200);

      await _seedAllocatedPayment(
        db: db,
        dao: paymentsDao,
        entry: entry,
        payment: payment,
      );

      await entriesDao.softDelete(entry.id);

      final entryRow = await (db.select(db.entries)
            ..where((row) => row.id.equals(entry.id)))
          .getSingle();
      final allocationRows = await (db.select(db.paymentAllocations)
            ..where((row) => row.paymentId.equals(payment.id)))
          .get();
      final creditRows = await (db.select(db.creditBalances)
            ..where((row) => row.sourcePaymentId.equals(payment.id)))
          .get();

      expect(entryRow.isDeleted, isTrue);
      expect(allocationRows, isEmpty);
      expect(creditRows, hasLength(1));
      expect(creditRows.single.remainingAmount, closeTo(200, 0.001));
    });

    test('restoring a deleted entry rebuilds allocations and closes it',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final paymentsDao = PaymentsDaoImpl(db);
      final entriesDao = EntriesDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-8',
        amount: 200,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-8', amount: 200);

      await _seedAllocatedPayment(
        db: db,
        dao: paymentsDao,
        entry: entry,
        payment: payment,
      );
      await entriesDao.softDelete(entry.id);
      await entriesDao.restore(entry.id);

      final entryRow = await (db.select(db.entries)
            ..where((row) => row.id.equals(entry.id)))
          .getSingle();
      final allocationRows = await (db.select(db.paymentAllocations)
            ..where((row) => row.entryId.equals(entry.id)))
          .get();
      final creditRows = await db.select(db.creditBalances).get();

      expect(entryRow.isDeleted, isFalse);
      expect(entryRow.status, EntryStatus.closed.name);
      expect(allocationRows, hasLength(1));
      expect(creditRows, isEmpty);
    });

    test('restoring a deleted payment rebuilds allocations and closes entry',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final paymentsDao = PaymentsDaoImpl(db);
      final entry = _makeEntry(
        id: 'entry-9',
        amount: 200,
        entryType: EntryType.receivable,
      );
      final payment = _makePayment(id: 'payment-9', amount: 200);

      await _seedAllocatedPayment(
        db: db,
        dao: paymentsDao,
        entry: entry,
        payment: payment,
      );
      await paymentsDao.softDelete(payment.id);
      await paymentsDao.restore(payment.id);

      final paymentRow = await (db.select(db.payments)
            ..where((row) => row.id.equals(payment.id)))
          .getSingle();
      final entryRow = await (db.select(db.entries)
            ..where((row) => row.id.equals(entry.id)))
          .getSingle();
      final allocationRows = await (db.select(db.paymentAllocations)
            ..where((row) => row.paymentId.equals(payment.id)))
          .get();

      expect(paymentRow.isDeleted, isFalse);
      expect(entryRow.status, EntryStatus.closed.name);
      expect(allocationRows, hasLength(1));
    });
  });
}

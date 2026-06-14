import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/data/entries_dao.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/data/payments_dao.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _seedContact(AppDatabase db, {String id = 'contact-1'}) async {
  final now = DateTime(2026, 1, 1, 10);
  await db.into(db.contacts).insertOnConflictUpdate(
        ContactsCompanion(
          id: Value(id),
          name: const Value('Test Contact'),
          type: const Value('both'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
}

Entry _entry({
  required String id,
  required int amount,
  DateTime? entryDate,
  String? contactId = 'contact-1',
  String currency = 'TMT',
  double rate = 20,
  EntryType entryType = EntryType.receivable,
  SettlementType settlementType = SettlementType.due,
}) {
  final now = DateTime(2026, 1, 1, 12);
  return Entry(
    id: id,
    contactId: contactId,
    entryType: entryType,
    amount: amount,
    currency: currency,
    rate: rate,
    amountTmt: currency == 'TMT' ? amount : (amount * rate).round(),
    amountUsd: currency == 'USD' ? amount : (amount / rate).round(),
    settlementType: settlementType,
    entryDate: entryDate ?? DateTime(2026, 1, 1),
    status: EntryStatus.open,
    createdAt: now,
    updatedAt: now,
  );
}

Payment _payment({
  required String id,
  required int amount,
  String contactId = 'contact-1',
  String currency = 'TMT',
  double rate = 20,
  PaymentDirection direction = PaymentDirection.received,
}) {
  final now = DateTime(2026, 1, 1, 13);
  return Payment(
    id: id,
    contactId: contactId,
    direction: direction,
    amount: amount,
    currency: currency,
    rate: rate,
    amountTmt: currency == 'TMT' ? amount : (amount * rate).round(),
    amountUsd: currency == 'USD' ? amount : (amount / rate).round(),
    method: PaymentMethod.cash,
    paymentDate: DateTime(2026, 1, 2),
    createdAt: now,
    updatedAt: now,
  );
}

Future<void> _savePayment({
  required PaymentsDaoImpl dao,
  required Payment payment,
  List<Entry> openEntries = const [],
}) async {
  final result = PaymentAllocationService().allocate(
    payment: payment,
    openEntries: openEntries,
  );
  await dao.savePaymentWithAllocations(
    payment: payment,
    allocations: result.allocations,
    updatedEntries: result.updatedEntries,
    newCreditBalance: result.newCreditBalance,
  );
}

void main() {
  group('EntriesDaoImpl', () {
    test('insert entry appears in watchAll', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);
      await _seedContact(db);

      await entriesDao.upsert(_entry(id: 'entry-1', amount: 10050));

      final entries = await entriesDao.watchAll().first;
      expect(entries.map((entry) => entry.id), contains('entry-1'));
      expect(entries.single.amount, 10050);
    });

    test('rejects null-contact debt entries', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);

      expect(
        () => entriesDao.upsert(
          _entry(
            id: 'orphan-debt',
            amount: 10000,
            contactId: null,
            settlementType: SettlementType.due,
          ),
        ),
        throwsArgumentError,
      );
    });

    test('insert entry with existing payment recomputes allocations', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);
      final paymentsDao = PaymentsDaoImpl(db);
      await _seedContact(db);
      final payment = _payment(id: 'payment-1', amount: 10000);

      await _savePayment(dao: paymentsDao, payment: payment);
      await entriesDao.upsert(_entry(id: 'entry-1', amount: 10000));

      final allocations = await db.select(db.paymentAllocations).get();
      final credits = await db.select(db.creditBalances).get();
      final entryRow = await db.select(db.entries).getSingle();

      expect(allocations, hasLength(1));
      expect(allocations.single.paymentId, payment.id);
      expect(allocations.single.entryId, 'entry-1');
      expect(allocations.single.appliedAmountEntryCurrency, 10000);
      expect(entryRow.status, EntryStatus.closed.name);
      expect(credits, isEmpty);
    });

    test('multiple entries allocate FIFO oldest first', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);
      final paymentsDao = PaymentsDaoImpl(db);
      await _seedContact(db);
      final payment = _payment(id: 'payment-1', amount: 15000);

      await _savePayment(dao: paymentsDao, payment: payment);
      await entriesDao.upsert(
        _entry(
          id: 'newer-entry',
          amount: 10000,
          entryDate: DateTime(2026, 1, 10),
        ),
      );
      await entriesDao.upsert(
        _entry(
          id: 'oldest-entry',
          amount: 10000,
          entryDate: DateTime(2026, 1, 1),
        ),
      );

      final allocations = await db.select(db.paymentAllocations).get();
      final appliedByEntry = {
        for (final allocation in allocations)
          allocation.entryId: allocation.appliedAmountEntryCurrency,
      };

      expect(appliedByEntry['oldest-entry'], 10000);
      expect(appliedByEntry['newer-entry'], 5000);
    });

    test('delete entry recomputes ledger and shifts allocations', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);
      final paymentsDao = PaymentsDaoImpl(db);
      await _seedContact(db);

      await _savePayment(
        dao: paymentsDao,
        payment: _payment(id: 'payment-1', amount: 15000),
      );
      await entriesDao.upsert(
        _entry(
          id: 'oldest-entry',
          amount: 10000,
          entryDate: DateTime(2026, 1, 1),
        ),
      );
      await entriesDao.upsert(
        _entry(
          id: 'newer-entry',
          amount: 10000,
          entryDate: DateTime(2026, 1, 10),
        ),
      );

      await entriesDao.softDelete('oldest-entry');

      final allocations = await db.select(db.paymentAllocations).get();
      final credits = await db.select(db.creditBalances).get();
      final newerRow = await (db.select(db.entries)
            ..where((row) => row.id.equals('newer-entry')))
          .getSingle();

      expect(allocations, hasLength(1));
      expect(allocations.single.entryId, 'newer-entry');
      expect(allocations.single.appliedAmountEntryCurrency, 10000);
      expect(newerRow.status, EntryStatus.closed.name);
      expect(credits, hasLength(1));
      expect(credits.single.remainingAmount, 5000);
    });

    test('cross-currency entry and payment apply conversion', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);
      final paymentsDao = PaymentsDaoImpl(db);
      await _seedContact(db);

      await _savePayment(
        dao: paymentsDao,
        payment: _payment(id: 'payment-usd', amount: 1000, currency: 'USD'),
      );
      await entriesDao.upsert(
        _entry(id: 'entry-tmt', amount: 20000, currency: 'TMT'),
      );

      final allocation = await db.select(db.paymentAllocations).getSingle();
      final entryRow = await db.select(db.entries).getSingle();

      expect(allocation.appliedAmountEntryCurrency, 20000);
      expect(allocation.appliedAmountTmt, 20000);
      expect(allocation.appliedAmountUsd, 1000);
      expect(entryRow.status, EntryStatus.closed.name);
    });

    test('soft-delete hides entry from watchAll and shows in watchDeleted',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final entriesDao = EntriesDaoImpl(db);
      await _seedContact(db);

      await entriesDao.upsert(_entry(id: 'entry-1', amount: 10000));
      await entriesDao.softDelete('entry-1');

      final activeEntries = await entriesDao.watchAll().first;
      final deletedEntries = await entriesDao.watchDeleted().first;

      expect(activeEntries, isEmpty);
      expect(deletedEntries.map((entry) => entry.id), contains('entry-1'));
    });
  });
}

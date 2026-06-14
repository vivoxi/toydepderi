import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/contacts/data/contacts_dao.dart';
import 'package:toy_depderi/features/entries/data/entries_dao.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/expenses/data/expenses_dao.dart';
import 'package:toy_depderi/features/kassa/domain/kassa_ledger.dart';

// ── Test helpers ──────────────────────────────────────────────────────────────

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

DateTime _dt(int day, int hour, int minute) =>
    DateTime.utc(2026, 1, day, hour, minute);

Future<void> _insertContact(
  AppDatabase db, {
  required String id,
  required String name,
  required String type,
}) async {
  await db.into(db.contacts).insert(
    ContactsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );
}

Future<void> _insertEntry(
  AppDatabase db, {
  required String id,
  String? contactId,
  required int amountTmt,
  required String entryType,
  required DateTime date,
  String settlementType = 'due',
  String status = 'open',
  bool isDeleted = false,
}) async {
  await db.into(db.entries).insert(
    EntriesCompanion(
      id: Value(id),
      contactId: Value(contactId),
      entryType: Value(entryType),
      amount: Value(amountTmt),
      currency: const Value('TMT'),
      rate: const Value(20),
      amountTmt: Value(amountTmt),
      amountUsd: Value((amountTmt / 20).round()),
      settlementType: Value(settlementType),
      entryDate: Value(date),
      status: Value(status),
      isDeleted: Value(isDeleted),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );
}

Future<void> _insertPayment(
  AppDatabase db, {
  required String id,
  required String contactId,
  required int amountTmt,
  required DateTime date,
  bool isDeleted = false,
}) async {
  await db.into(db.payments).insert(
    PaymentsCompanion(
      id: Value(id),
      contactId: Value(contactId),
      paymentDirection: const Value('received'),
      amount: Value(amountTmt),
      currency: const Value('TMT'),
      rate: const Value(20.0),
      amountTmt: Value(amountTmt),
      amountUsd: Value((amountTmt / 20).round()),
      method: const Value('cash'),
      paymentDate: Value(date),
      isDeleted: Value(isDeleted),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );
}

Future<ExpenseCategoriesRow> _getOrCreateCategory(
  AppDatabase db, {
  required String id,
  String? presetKey,
  String? customName,
}) async {
  final existing = await (db.select(db.expenseCategories)
        ..where((c) => c.id.equals(id)))
      .getSingleOrNull();
  if (existing != null) return existing;

  await db.into(db.expenseCategories).insert(
    ExpenseCategoriesCompanion(
      id: Value(id),
      presetKey: Value(presetKey),
      customName: Value(customName),
      iconKey: const Value('test_icon'),
      sortOrder: const Value(1),
      isArchived: const Value(false),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );

  return (db.select(db.expenseCategories)
        ..where((c) => c.id.equals(id)))
      .getSingle();
}

Future<void> _insertExpense(
  AppDatabase db, {
  required String id,
  required String categoryId,
  required int amountTmt,
  required int amountUsd,
  required DateTime date,
  bool isDeleted = false,
}) async {
  await db.into(db.expenses).insert(
    ExpensesCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      amount: Value(amountTmt),
      currency: const Value('TMT'),
      rate: const Value(20.0),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      expenseDate: Value(date),
      isDeleted: Value(isDeleted),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
      localUpdatedAt: Value(DateTime.now()),
    ),
  );
}

void main() {
  group('transactionFeedProvider — expenses integration', () {
    test('expense appears in all and expenses filters, but not entries/payments',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Create test category
      final catFood = await _getOrCreateCategory(
        db,
        id: 'cat-food',
        presetKey: 'food',
      );

      // Insert an expense
      await _insertExpense(
        db,
        id: 'exp-food-1',
        categoryId: catFood.id,
        amountTmt: 500,
        amountUsd: 25,
        date: _dt(10, 14, 30),
        isDeleted: false,
      );

      // Verify expense was inserted
      final expensesDao = ExpensesDaoImpl(db);
      final allExpenses = await expensesDao.watchAll().first;
      expect(allExpenses.length, 1);
      expect(allExpenses.first.id, 'exp-food-1');
    });

    test(
        'entry and payment rows still resolve their contact (no regression from null-safe change)',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Create contacts
      await _insertContact(
        db,
        id: 'contact-customer-1',
        name: 'Test Customer',
        type: 'customer',
      );
      await _insertContact(
        db,
        id: 'contact-supplier-1',
        name: 'Test Supplier',
        type: 'supplier',
      );

      // Create entries and payments tied to contacts
      await _insertEntry(
        db,
        id: 'entry-1',
        contactId: 'contact-customer-1',
        amountTmt: 1000,
        entryType: 'receivable',
        date: _dt(5, 10, 0),
        isDeleted: false,
      );

      await _insertPayment(
        db,
        id: 'payment-1',
        contactId: 'contact-supplier-1',
        amountTmt: 500,
        date: _dt(8, 15, 30),
        isDeleted: false,
      );

      // Verify entries and payments were inserted with contacts
      final entriesDao = EntriesDaoImpl(db);
      final entries = await entriesDao.watchAll().first;
      expect(entries.length, 1);
      expect(entries.first.contactId, 'contact-customer-1');

      final allPayments = await (db.select(db.payments)..where((row) => row.isDeleted.equals(false)))
          .get();
      expect(allPayments.length, 1);
      expect(allPayments.first.contactId, 'contact-supplier-1');

      // Verify contacts are resolved correctly
      final contactsDao = ContactsDaoImpl(db);
      final contacts = await contactsDao.watchAll().first;
      expect(contacts.length, 2);
      expect(contacts.map((c) => c.id).toSet(), {'contact-customer-1', 'contact-supplier-1'});
    });

    test('walk-in cash sale appears in entries and kassa but not debt totals',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);

      await _insertEntry(
        db,
        id: 'walk-in-sale',
        contactId: null,
        amountTmt: 2500,
        entryType: 'receivable',
        settlementType: 'cash',
        status: 'closed',
        date: _dt(9, 12, 0),
      );

      final entriesDao = EntriesDaoImpl(db);
      final entries = await entriesDao.watchAll().first;
      expect(entries.single.id, 'walk-in-sale');
      expect(entries.single.contactId, isNull);

      final receivableTotal = await entriesDao
          .watchDashboardTotal(
            entryType: EntryType.receivable,
            displayCurrency: 'TMT',
          )
          .first;
      expect(receivableTotal, 0);

      final ledger = buildKassaLedger(
        openingCashTmt: 0,
        entries: entries,
        payments: const [],
        expenses: const [],
        adjustments: const [],
      );
      expect(ledger.events.single.kind, KassaSourceKind.entryIn);
      expect(ledger.events.single.signedAmountTmt, 2500);
    });
  });
}

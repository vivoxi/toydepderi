import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/contacts/data/contacts_dao.dart';
import 'package:toy_depderi/features/entries/data/entries_dao.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _seedContact(AppDatabase db, String id) async {
  final now = DateTime(2026, 1, 1, 10);
  await db.into(db.contacts).insertOnConflictUpdate(
        ContactsCompanion(
          id: Value(id),
          name: Value('Contact $id'),
          type: const Value('both'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
}

Entry _entry(String id, String contactId) {
  final now = DateTime(2026, 1, 1, 12);
  return Entry(
    id: id,
    contactId: contactId,
    entryType: EntryType.receivable,
    amount: 10000,
    currency: 'TMT',
    rate: 20,
    amountTmt: 10000,
    amountUsd: 500,
    settlementType: SettlementType.due,
    entryDate: DateTime(2026, 1, 1),
    status: EntryStatus.open,
    createdAt: now,
    updatedAt: now,
  );
}

Future<int> _activeEntryCount(AppDatabase db) async {
  final rows = await (db.select(db.entries)
        ..where((e) => e.isDeleted.equals(false)))
      .get();
  return rows.length;
}

void main() {
  late AppDatabase db;
  late ContactsDaoImpl contactsDao;
  late EntriesDaoImpl entriesDao;

  setUp(() {
    db = _memoryDb();
    contactsDao = ContactsDaoImpl(db);
    entriesDao = EntriesDaoImpl(db);
  });

  tearDown(() => db.close());

  test('softDelete cascades to the contact ledger; restore brings it back',
      () async {
    await _seedContact(db, 'c1');
    await entriesDao.upsert(_entry('e1', 'c1'));
    expect(await _activeEntryCount(db), 1);

    await contactsDao.softDelete('c1');
    expect(await _activeEntryCount(db), 0,
        reason: 'deleting a contact must remove its entries from the ledger');

    await contactsDao.restore('c1');
    expect(await _activeEntryCount(db), 1,
        reason: 'restore must bring back the cascade-deleted entries');
  });

  test('restore does not revive entries deleted individually before the contact',
      () async {
    await _seedContact(db, 'c1');
    await entriesDao.upsert(_entry('e1', 'c1'));
    await entriesDao.upsert(_entry('e2', 'c1'));

    // e1 deleted on its own, earlier.
    await entriesDao.softDelete('e1');
    await contactsDao.softDelete('c1');
    expect(await _activeEntryCount(db), 0);

    await contactsDao.restore('c1');
    final active = await (db.select(db.entries)
          ..where((e) => e.isDeleted.equals(false)))
        .get();
    expect(active.map((e) => e.id), ['e2'],
        reason: 'only the cascade-deleted entry should return, not e1');
  });

  test('permanentDelete removes a contact with ledger rows without FK error',
      () async {
    await _seedContact(db, 'c1');
    await entriesDao.upsert(_entry('e1', 'c1'));
    await contactsDao.softDelete('c1');

    await contactsDao.permanentDelete('c1');

    final contacts = await db.select(db.contacts).get();
    final entries = await db.select(db.entries).get();
    expect(contacts, isEmpty);
    expect(entries, isEmpty,
        reason: 'children must be cascade-deleted, not orphaned');
  });
}

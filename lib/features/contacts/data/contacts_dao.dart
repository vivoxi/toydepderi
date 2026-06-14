import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/contacts/data/contacts_repository.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';

part 'contacts_dao.g.dart';

@DriftAccessor(tables: [Contacts])
class ContactsDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$ContactsDaoImplMixin
    implements ContactsRepository {
  ContactsDaoImpl(super.db);

  @override
  Stream<List<Contact>> watchAll({bool favoritesFirst = true}) {
    final query = select(contacts)..where((c) => c.isDeleted.equals(false));
    if (favoritesFirst) {
      query.orderBy([
        (c) => OrderingTerm(expression: c.isFavorite, mode: OrderingMode.desc),
        (c) => OrderingTerm(expression: c.name),
      ]);
    } else {
      query.orderBy([(c) => OrderingTerm(expression: c.name)]);
    }
    return query.watch().map((rows) => rows.map(_rowToContact).toList());
  }

  @override
  Stream<List<Contact>> watchDeleted() {
    return (select(contacts)..where((c) => c.isDeleted.equals(true)))
        .watch()
        .map((rows) => rows.map(_rowToContact).toList());
  }

  @override
  Stream<Contact?> watchById(String id) {
    return (select(contacts)
          ..where((c) => c.id.equals(id) & c.isDeleted.equals(false)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _rowToContact(row));
  }

  @override
  Future<Contact?> getById(String id) async {
    final row = await (select(contacts)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _rowToContact(row);
  }

  @override
  Future<void> upsert(Contact contact) async {
    await into(contacts).insertOnConflictUpdate(_contactToCompanion(contact));
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now();
    final db = attachedDatabase;
    await db.transaction(() async {
      await (update(contacts)..where((c) => c.id.equals(id))).write(
        ContactsCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      // Cascade: hide this contact's still-active ledger rows so they leave the
      // dashboard/contact totals. The cascadeDeleted flag marks exactly this set
      // so restore() revives them without reviving individually-deleted rows.
      await (db.update(db.entries)
            ..where(
              (e) => e.contactId.equals(id) & e.isDeleted.equals(false),
            ))
          .write(EntriesCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(now),
        cascadeDeleted: const Value(true),
        updatedAt: Value(now),
      ));
      await (db.update(db.payments)
            ..where(
              (p) => p.contactId.equals(id) & p.isDeleted.equals(false),
            ))
          .write(PaymentsCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(now),
        cascadeDeleted: const Value(true),
        updatedAt: Value(now),
      ));
    });
  }

  @override
  Future<void> restore(String id) async {
    final db = attachedDatabase;
    final now = DateTime.now();
    await db.transaction(() async {
      await (update(contacts)..where((c) => c.id.equals(id))).write(
        ContactsCompanion(
          isDeleted: const Value(false),
          deletedAt: const Value(null),
          updatedAt: Value(now),
        ),
      );
      // Restore only the ledger rows that were cascade-deleted with this
      // contact; rows deleted individually keep their deleted state.
      await (db.update(db.entries)
            ..where(
              (e) => e.contactId.equals(id) & e.cascadeDeleted.equals(true),
            ))
          .write(EntriesCompanion(
        isDeleted: const Value(false),
        deletedAt: const Value(null),
        cascadeDeleted: const Value(false),
        updatedAt: Value(now),
      ));
      await (db.update(db.payments)
            ..where(
              (p) => p.contactId.equals(id) & p.cascadeDeleted.equals(true),
            ))
          .write(PaymentsCompanion(
        isDeleted: const Value(false),
        deletedAt: const Value(null),
        cascadeDeleted: const Value(false),
        updatedAt: Value(now),
      ));
    });
  }

  @override
  Future<void> permanentDelete(String id) async {
    final db = attachedDatabase;
    await db.transaction(() async {
      final entryIds = await (db.selectOnly(db.entries)
            ..addColumns([db.entries.id])
            ..where(db.entries.contactId.equals(id)))
          .map((r) => r.read(db.entries.id)!)
          .get();
      final paymentIds = await (db.selectOnly(db.payments)
            ..addColumns([db.payments.id])
            ..where(db.payments.contactId.equals(id)))
          .map((r) => r.read(db.payments.id)!)
          .get();

      // Delete children before parents so FK constraints (foreign_keys = ON)
      // are satisfied instead of aborting the delete.
      if (entryIds.isNotEmpty || paymentIds.isNotEmpty) {
        await (db.delete(db.paymentAllocations)
              ..where(
                (pa) =>
                    pa.entryId.isIn(entryIds) | pa.paymentId.isIn(paymentIds),
              ))
            .go();
      }
      await (db.delete(db.creditBalances)..where((cb) => cb.contactId.equals(id)))
          .go();
      await (db.delete(db.payments)..where((p) => p.contactId.equals(id))).go();
      await (db.delete(db.entries)..where((e) => e.contactId.equals(id))).go();
      await (delete(contacts)..where((c) => c.id.equals(id))).go();
    });
  }

  // ── Mapping helpers ────────────────────────────────────────────────────────

  Contact _rowToContact(ContactRow row) {
    return Contact(
      id: row.id,
      name: row.name,
      phone: row.phone,
      type: ContactType.values.byName(row.type),
      note: row.note,
      isFavorite: row.isFavorite,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  ContactsCompanion _contactToCompanion(Contact contact) {
    return ContactsCompanion(
      id: Value(contact.id),
      name: Value(contact.name),
      phone: Value(contact.phone),
      type: Value(contact.type.name),
      note: Value(contact.note),
      isFavorite: Value(contact.isFavorite),
      isDeleted: const Value(false),
      deletedAt: const Value(null),
      createdAt: Value(contact.createdAt),
      updatedAt: Value(contact.updatedAt),
      localUpdatedAt: Value(DateTime.now()),
    );
  }
}

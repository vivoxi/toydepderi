import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Reads and mutates people + guest invitations (the matrix data).
class GuestDao {
  final AppDatabase _db;
  GuestDao(this._db);

  Stream<List<PersonRow>> watchPeople(String householdId) {
    final query = _db.select(_db.people)
      ..where((p) => p.householdId.equals(householdId) & p.isDeleted.equals(false))
      ..orderBy([(p) => OrderingTerm(expression: p.fullName)]);
    return query.watch();
  }

  /// All invitations across the given events (the matrix cells).
  Stream<List<GuestInvitationRow>> watchInvitations(List<String> eventIds) {
    if (eventIds.isEmpty) return Stream.value(const []);
    final query = _db.select(_db.guestInvitations)
      ..where((g) => g.eventId.isIn(eventIds));
    return query.watch();
  }

  Future<String> addPerson({
    required String householdId,
    required String fullName,
    String? relation,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.people).insert(PeopleCompanion.insert(
          id: id,
          householdId: householdId,
          fullName: fullName,
          relation: Value(relation),
          createdAt: now,
          updatedAt: now,
        ));
    return id;
  }

  /// Bulk-adds people from a list of names: trims each, skips blanks, and
  /// de-duplicates (case-insensitively) within the batch. Returns the count
  /// inserted.
  Future<int> addPeople({
    required String householdId,
    required List<String> names,
  }) async {
    final seen = <String>{};
    final toInsert = <String>[];
    for (final raw in names) {
      final name = raw.trim();
      if (name.isEmpty) continue;
      if (!seen.add(name.toLowerCase())) continue;
      toInsert.add(name);
    }
    if (toInsert.isEmpty) return 0;
    final now = DateTime.now();
    await _db.batch((b) {
      for (final name in toInsert) {
        b.insert(
          _db.people,
          PeopleCompanion.insert(
            id: _uuid.v4(),
            householdId: householdId,
            fullName: name,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
    });
    return toInsert.length;
  }

  /// Invites the person to the event if not already invited, or removes the
  /// invitation if they were — the matrix cell toggle.
  Future<void> toggleInvitation({
    required String eventId,
    required String personId,
  }) async {
    final existing = await (_db.select(_db.guestInvitations)
          ..where((g) => g.eventId.equals(eventId) & g.personId.equals(personId)))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(_db.guestInvitations)
            ..where((g) => g.id.equals(existing.id)))
          .go();
    } else {
      final now = DateTime.now();
      await _db.into(_db.guestInvitations).insert(GuestInvitationsCompanion.insert(
            id: _uuid.v4(),
            eventId: eventId,
            personId: personId,
            createdAt: now,
            updatedAt: now,
          ));
    }
  }

  /// Sets the party size for an existing invitation (how many people this
  /// invite represents — e.g. a whole household).
  Future<void> setPartySize({
    required String eventId,
    required String personId,
    required int partySize,
  }) async {
    await (_db.update(_db.guestInvitations)
          ..where((g) => g.eventId.equals(eventId) & g.personId.equals(personId)))
        .write(GuestInvitationsCompanion(
      partySize: Value(partySize),
      updatedAt: Value(DateTime.now()),
    ));
  }
}

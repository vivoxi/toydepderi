import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// An event plus its live headcount (Σ partySize across its invitations).
class EventWithHeadcount {
  final EventRow event;
  final int headcount;
  const EventWithHeadcount(this.event, this.headcount);
}

/// Reads the active toý and its event sequence. Headcount is the sum of
/// `partySize` over each event's guest invitations.
class ToyDao {
  final AppDatabase _db;
  ToyDao(this._db);

  Stream<ToyRow?> watchActiveToy() {
    final query = _db.select(_db.toys)
      ..where((t) => t.isActive.equals(true))
      ..limit(1);
    return query.watchSingleOrNull();
  }

  Stream<List<EventWithHeadcount>> watchEvents(String toyId) {
    final query = _db.select(_db.events)
      ..where((e) => e.toyId.equals(toyId) & e.isArchived.equals(false))
      ..orderBy([(e) => OrderingTerm(expression: e.sortOrder)]);

    return query.watch().asyncMap((events) async {
      final result = <EventWithHeadcount>[];
      for (final event in events) {
        result.add(EventWithHeadcount(event, await _headcount(event.id)));
      }
      return result;
    });
  }

  Future<int> _headcount(String eventId) async {
    final sum = _db.guestInvitations.partySize.sum();
    final query = _db.selectOnly(_db.guestInvitations)
      ..addColumns([sum])
      ..where(_db.guestInvitations.eventId.equals(eventId));
    final row = await query.getSingleOrNull();
    return row?.read(sum) ?? 0;
  }

  /// Adds an event to the end of the toý's sequence. Returns the new id.
  Future<String> addEvent({
    required String toyId,
    required String name,
    String? side,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final nextOrder = await _maxSortOrder(toyId) + 1;
    await _db.into(_db.events).insert(EventsCompanion.insert(
          id: id,
          toyId: toyId,
          name: name,
          side: Value(side),
          sortOrder: Value(nextOrder),
          createdAt: now,
          updatedAt: now,
        ));
    return id;
  }

  Future<int> _maxSortOrder(String toyId) async {
    final maxExp = _db.events.sortOrder.max();
    final query = _db.selectOnly(_db.events)
      ..addColumns([maxExp])
      ..where(_db.events.toyId.equals(toyId));
    final row = await query.getSingleOrNull();
    return row?.read(maxExp) ?? 0;
  }

  /// Renames an event.
  Future<void> renameEvent(String eventId, String name) async {
    await (_db.update(_db.events)..where((e) => e.id.equals(eventId))).write(
      EventsCompanion(name: Value(name), updatedAt: Value(DateTime.now())),
    );
  }

  /// Soft-deletes an event by archiving it. `watchEvents` filters archived
  /// rows, so the event leaves the list while its invitations/gifts (which
  /// reference it) stay intact.
  Future<void> deleteEvent(String eventId) async {
    await (_db.update(_db.events)..where((e) => e.id.equals(eventId))).write(
      EventsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Persists a new event order. `orderedEventIds` is the full list of event
  /// ids in their desired order; each row's `sortOrder` becomes its index.
  Future<void> reorderEvents(List<String> orderedEventIds) async {
    await _db.transaction(() async {
      final now = DateTime.now();
      for (var i = 0; i < orderedEventIds.length; i++) {
        await (_db.update(_db.events)
              ..where((e) => e.id.equals(orderedEventIds[i])))
            .write(EventsCompanion(sortOrder: Value(i), updatedAt: Value(now)));
      }
    });
  }
}

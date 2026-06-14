import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';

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
}

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/toy/data/toy_dao.dart';

void main() {
  late AppDatabase db;
  late ToyDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = ToyDao(db);
  });
  tearDown(() async => db.close());

  test('watchActiveToy returns the seeded active toý', () async {
    final toy = await dao.watchActiveToy().first;
    expect(toy, isNotNull);
    expect(toy!.id, 'toy-default');
  });

  test('event headcount is the sum of invitation partySizes', () async {
    final now = DateTime.now();
    await db.into(db.people).insert(PeopleCompanion.insert(
          id: 'p1',
          householdId: 'hh-default',
          fullName: 'Myrat kaka',
          createdAt: now,
          updatedAt: now,
        ));
    await db.into(db.guestInvitations).insert(GuestInvitationsCompanion.insert(
          id: 'inv1',
          eventId: 'evt-nika',
          personId: 'p1',
          createdAt: now,
          updatedAt: now,
          partySize: const Value(5),
        ));

    final events = await dao.watchEvents('toy-default').first;
    final nika = events.firstWhere((e) => e.event.id == 'evt-nika');
    final gudacylyk = events.firstWhere((e) => e.event.id == 'evt-gudacylyk');

    expect(nika.headcount, 5);
    expect(gudacylyk.headcount, 0);
    expect(events.first.event.id, 'evt-gudacylyk'); // ordered by sortOrder
  });

  test('addEvent appends a new event after the seeded sequence', () async {
    final id = await dao.addEvent(toyId: 'toy-default', name: 'Toý baýramy');
    final events = await dao.watchEvents('toy-default').first;
    expect(events.length, 5);
    expect(events.last.event.id, id);
    expect(events.last.event.name, 'Toý baýramy');
    expect(events.last.headcount, 0);
  });

  test('renameEvent updates the event name', () async {
    await dao.renameEvent('evt-nika', 'Nika toýy');
    final events = await dao.watchEvents('toy-default').first;
    final nika = events.firstWhere((e) => e.event.id == 'evt-nika');
    expect(nika.event.name, 'Nika toýy');
  });

  test('deleteEvent archives the event so it leaves the live list', () async {
    await dao.deleteEvent('evt-oglan-oyi');
    final events = await dao.watchEvents('toy-default').first;
    expect(events.any((e) => e.event.id == 'evt-oglan-oyi'), isFalse);
    expect(events.length, 3);
  });

  test('reorderEvents persists the given order', () async {
    final before = await dao.watchEvents('toy-default').first;
    final ids = before.map((e) => e.event.id).toList();
    final reversed = ids.reversed.toList();
    await dao.reorderEvents(reversed);
    final after = await dao.watchEvents('toy-default').first;
    expect(after.map((e) => e.event.id).toList(), reversed);
  });
}

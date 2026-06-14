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
}

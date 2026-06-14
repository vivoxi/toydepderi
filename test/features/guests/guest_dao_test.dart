import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/guests/data/guest_dao.dart';

void main() {
  late AppDatabase db;
  late GuestDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = GuestDao(db);
  });
  tearDown(() async => db.close());

  test('addPerson then toggleInvitation invites and uninvites', () async {
    final personId =
        await dao.addPerson(householdId: 'hh-default', fullName: 'Myrat kaka');

    expect((await dao.watchPeople('hh-default').first).length, 1);
    expect(await dao.watchInvitations(['evt-nika']).first, isEmpty);

    // Invite
    await dao.toggleInvitation(eventId: 'evt-nika', personId: personId);
    var invitations = await dao.watchInvitations(['evt-nika']).first;
    expect(invitations.length, 1);
    expect(invitations.single.partySize, 1);

    // Toggle off
    await dao.toggleInvitation(eventId: 'evt-nika', personId: personId);
    expect(await dao.watchInvitations(['evt-nika']).first, isEmpty);
  });

  test('setPartySize updates the headcount of an invitation', () async {
    final personId = await dao.addPerson(
        householdId: 'hh-default', fullName: 'Aman aga maşgalasy');
    await dao.toggleInvitation(eventId: 'evt-gelin-toyy', personId: personId);
    await dao.setPartySize(
        eventId: 'evt-gelin-toyy', personId: personId, partySize: 8);

    final inv = (await dao.watchInvitations(['evt-gelin-toyy']).first).single;
    expect(inv.partySize, 8);
  });

  test('addPeople bulk-inserts trimmed, non-blank, de-duplicated names',
      () async {
    final count = await dao.addPeople(
      householdId: 'hh-default',
      names: ['Myrat kaka', '  Aman aga  ', '', '   ', 'Myrat kaka'],
    );
    expect(count, 2);
    final people = await dao.watchPeople('hh-default').first;
    expect(people.map((p) => p.fullName).toSet(), {'Myrat kaka', 'Aman aga'});
  });
}

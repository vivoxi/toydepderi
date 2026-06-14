import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    addTearDown(container.dispose);
  });

  group('invitedKeysProvider', () {
    test('returns an empty set when there are no invitations', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');
      await container.read(toyEventsProvider.future);

      final invitedKeys = await container.read(invitedKeysProvider.future);

      expect(invitedKeys, isEmpty);
    });

    test('contains keys for each invited event and person', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');
      await container.read(toyEventsProvider.future);

      final guests = container.read(guestDaoProvider);
      final personId = await guests.addPerson(
        householdId: toy!.householdId,
        fullName: 'Döwlet aga',
      );
      await guests.toggleInvitation(eventId: 'evt-nika', personId: personId);
      await guests.toggleInvitation(
        eventId: 'evt-gelin-toyy',
        personId: personId,
      );

      final invitedKeys = await container.read(invitedKeysProvider.future);
      final expectedKeys = {'evt-nika|$personId', 'evt-gelin-toyy|$personId'};

      expect(invitedKeys, expectedKeys);
    });

    test('removes a key when the same invitation is toggled twice', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');
      await container.read(toyEventsProvider.future);

      final guests = container.read(guestDaoProvider);
      final personId = await guests.addPerson(
        householdId: toy!.householdId,
        fullName: 'Mähri daýza',
      );
      await guests.toggleInvitation(eventId: 'evt-nika', personId: personId);
      await guests.toggleInvitation(eventId: 'evt-nika', personId: personId);

      final invitedKeys = await container.read(invitedKeysProvider.future);
      final toggledKey = 'evt-nika|$personId';

      expect(invitedKeys, isNot(contains(toggledKey)));
    });
  });

  group('invitationPartySizesProvider', () {
    test('maps each invitation key to its party size', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');
      await container.read(toyEventsProvider.future);

      final guests = container.read(guestDaoProvider);
      final personId = await guests.addPerson(
        householdId: toy!.householdId,
        fullName: 'Aman aga maşgalasy',
      );
      await guests.toggleInvitation(eventId: 'evt-nika', personId: personId);
      await guests.setPartySize(
          eventId: 'evt-nika', personId: personId, partySize: 6);

      final sizes =
          await container.read(invitationPartySizesProvider.future);
      expect(sizes['evt-nika|$personId'], 6);
    });
  });
}

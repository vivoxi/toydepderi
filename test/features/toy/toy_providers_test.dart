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

  group('toyTotalGuestsProvider', () {
    test('returns zero when there are no invitations', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');

      final events = await container.read(toyEventsProvider.future);
      final expectedTotal = events.fold<int>(
        0,
        (maximum, event) =>
            event.headcount > maximum ? event.headcount : maximum,
      );

      expect(expectedTotal, 0);
      expect(container.read(toyTotalGuestsProvider), expectedTotal);
    });

    test('returns the maximum single-event headcount', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');

      const nikaPartySize = 5;
      const gudacylykPartySize = 3;
      final guests = container.read(guestDaoProvider);
      final personId = await guests.addPerson(
        householdId: toy!.householdId,
        fullName: 'Döwlet aga',
      );
      await guests.toggleInvitation(eventId: 'evt-nika', personId: personId);
      await guests.setPartySize(
        eventId: 'evt-nika',
        personId: personId,
        partySize: nikaPartySize,
      );
      await guests.toggleInvitation(
        eventId: 'evt-gudacylyk',
        personId: personId,
      );
      await guests.setPartySize(
        eventId: 'evt-gudacylyk',
        personId: personId,
        partySize: gudacylykPartySize,
      );

      final events = await container.read(toyEventsProvider.future);
      final expectedTotal = [
        nikaPartySize,
        gudacylykPartySize,
      ].reduce((a, b) => a > b ? a : b);

      expect(
        events.firstWhere((event) => event.event.id == 'evt-nika').headcount,
        nikaPartySize,
      );
      expect(
        events
            .firstWhere((event) => event.event.id == 'evt-gudacylyk')
            .headcount,
        gudacylykPartySize,
      );
      expect(container.read(toyTotalGuestsProvider), expectedTotal);
    });
  });

  group('toyEventsProvider', () {
    test('returns the seeded events ordered by sortOrder', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');

      final events = await container.read(toyEventsProvider.future);
      final eventIds = events.map((event) => event.event.id).toList();
      final sortOrders = events.map((event) => event.event.sortOrder).toList();

      expect(eventIds, hasLength(4));
      expect(eventIds.first, 'evt-gudacylyk');
      expect(sortOrders, orderedEquals([...sortOrders]..sort()));
    });
  });
}

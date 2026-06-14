import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';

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

  test('giftDirectionProvider defaults to received', () {
    expect(container.read(giftDirectionProvider), 'received');
  });

  test('recentGiftsProvider follows the selected direction', () async {
    const receivedDirection = 'received';
    const givenDirection = 'given';
    final guests = container.read(guestDaoProvider);
    final personId = await guests.addPerson(
      householdId: 'hh-default',
      fullName: 'Döwlet aga',
    );
    final gifts = container.read(giftDaoProvider);
    final receivedGiftId = await gifts.addGift(
      personId: personId,
      direction: receivedDirection,
      cashAmount: 10000,
      date: DateTime(2026, 10, 1),
    );
    final givenGiftId = await gifts.addGift(
      personId: personId,
      direction: givenDirection,
      cashAmount: 5000,
      date: DateTime(2026, 10, 2),
    );

    final receivedGifts = await container.read(recentGiftsProvider.future);
    expect(receivedGifts.map((gift) => gift.gift.id).toSet(), {receivedGiftId});
    expect(receivedGifts.map((gift) => gift.gift.direction).toSet(), {
      receivedDirection,
    });

    container.read(giftDirectionProvider.notifier).state = givenDirection;
    final givenGifts = await container.read(recentGiftsProvider.future);
    expect(givenGifts.map((gift) => gift.gift.id).toSet(), {givenGiftId});
    expect(givenGifts.map((gift) => gift.gift.direction).toSet(), {
      givenDirection,
    });
  });

  test('personGiftsProvider returns gifts in both directions', () async {
    const receivedDirection = 'received';
    const givenDirection = 'given';
    final guests = container.read(guestDaoProvider);
    final personId = await guests.addPerson(
      householdId: 'hh-default',
      fullName: 'Mähri daýza',
    );
    final gifts = container.read(giftDaoProvider);
    final receivedGiftId = await gifts.addGift(
      personId: personId,
      direction: receivedDirection,
      date: DateTime(2026, 9, 1),
    );
    final givenGiftId = await gifts.addGift(
      personId: personId,
      direction: givenDirection,
      date: DateTime(2026, 9, 2),
    );

    final personGifts = await container.read(
      personGiftsProvider(personId).future,
    );

    expect(personGifts.map((gift) => gift.gift.id).toSet(), {
      receivedGiftId,
      givenGiftId,
    });
    expect(personGifts.map((gift) => gift.gift.direction).toSet(), {
      receivedDirection,
      givenDirection,
    });
    expect(personGifts.map((gift) => gift.gift.personId).toSet(), {personId});
  });
}

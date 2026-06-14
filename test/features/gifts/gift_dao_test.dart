import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_format.dart';
import 'package:toy_depderi/features/guests/data/guest_dao.dart';

void main() {
  late AppDatabase db;
  late GiftDao gifts;
  late GuestDao guests;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gifts = GiftDao(db);
    guests = GuestDao(db);
  });
  tearDown(() async => db.close());

  test('a multi-component gift round-trips with cash + items', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Myrat kaka');
    await gifts.addGift(
      personId: personId,
      direction: 'received',
      cashAmount: 500000,
      date: DateTime(2026, 10, 18),
      items: const [(type: 'haly', qty: 1), (type: 'janly', qty: 1)],
    );

    final received = await gifts.watchRecentGifts('received').first;
    expect(received.length, 1);
    expect(received.single.personName, 'Myrat kaka');
    expect(received.single.gift.cashAmount, 500000);
    expect(received.single.items.length, 2);
    expect(formatGiftSummary(received.single), '5,000 manat · haly · janly');
  });

  test('reciprocity shows both directions for a person', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Aman aga');
    await gifts.addGift(
      personId: personId,
      direction: 'received',
      cashAmount: 300000,
      date: DateTime(2026, 10, 18),
    );
    await gifts.addGift(
      personId: personId,
      direction: 'given',
      cashAmount: 200000,
      occasion: "Aman aga ogly toýy",
      date: DateTime(2027, 5, 1),
    );

    final all = await gifts.watchPersonGifts(personId).first;
    expect(all.length, 2);
    expect(all.where((g) => g.gift.direction == 'received').length, 1);
    expect(all.where((g) => g.gift.direction == 'given').length, 1);

    // The "given" ledger must not contain the received gift, and vice versa.
    expect((await gifts.watchRecentGifts('given').first).length, 1);
  });

  test('formatMoney handles USD and thousands', () {
    expect(formatMoney(1234500, 'TMT'), '12,345 manat');
    expect(formatMoney(100050, 'USD'), '1,000.5 USD');
  });

  test('softDeleteGift removes the gift from the ledger', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Nury aga');
    final giftId = await gifts.addGift(
      personId: personId,
      direction: 'received',
      cashAmount: 100000,
      date: DateTime(2026, 10, 18),
    );

    expect((await gifts.watchRecentGifts('received').first).length, 1);

    await gifts.softDeleteGift(giftId);

    expect((await gifts.watchRecentGifts('received').first), isEmpty);
    expect((await gifts.watchPersonGifts(personId).first), isEmpty);
  });

  test('recentItemTypes returns the distinct set of prior item types',
      () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Hojam aga');

    expect(await gifts.recentItemTypes(), isEmpty);

    await gifts.addGift(
      personId: personId,
      direction: 'received',
      date: DateTime(2026, 10, 18),
      items: const [(type: 'serwiz', qty: 1), (type: 'haly', qty: 1)],
    );
    await gifts.addGift(
      personId: personId,
      direction: 'received',
      date: DateTime(2026, 10, 19),
      items: const [(type: 'çäýnek', qty: 1), (type: 'serwiz', qty: 1)],
    );

    // Distinct (serwiz appears twice → once), all prior types present. Recency
    // ordering across sessions is best-effort (createdAt is second-resolution),
    // so order is not asserted here.
    final types = await gifts.recentItemTypes();
    expect(types.length, 3);
    expect(types.toSet(), {'çäýnek', 'serwiz', 'haly'});
  });

  test('recentItemTypes honours the limit', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Limit aga');
    await gifts.addGift(
      personId: personId,
      direction: 'received',
      date: DateTime(2026, 10, 18),
      items: const [
        (type: 'a', qty: 1),
        (type: 'b', qty: 1),
        (type: 'c', qty: 1),
      ],
    );

    expect((await gifts.recentItemTypes(limit: 2)).length, 2);
  });
}

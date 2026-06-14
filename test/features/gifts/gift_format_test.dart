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

  Future<GiftWithDetails> addReceivedGift({
    int cashAmount = 0,
    String currency = 'TMT',
    List<GiftItemInput> items = const [],
  }) async {
    final personId = await guests.addPerson(
      householdId: 'hh-default',
      fullName: 'Myrat kaka',
    );
    await gifts.addGift(
      personId: personId,
      direction: 'received',
      cashAmount: cashAmount,
      currency: currency,
      date: DateTime(2026, 10, 18),
      items: items,
    );

    final received = await gifts.watchRecentGifts('received').first;
    expect(received, hasLength(1));
    return received.single;
  }

  group('formatGiftSummary', () {
    test('formats a cash-only gift', () async {
      final gift = await addReceivedGift(cashAmount: 300000);

      expect(formatGiftSummary(gift), '3,000 manat');
    });

    test('formats quantity-one items in insertion order', () async {
      final gift = await addReceivedGift(
        items: const [(type: 'haly', qty: 1), (type: 'altyn', qty: 1)],
      );

      expect(formatGiftSummary(gift), 'haly · altyn');
    });

    test('prefixes an item whose quantity is greater than one', () async {
      final gift = await addReceivedGift(
        items: const [(type: 'janly', qty: 2)],
      );

      expect(formatGiftSummary(gift), '2 janly');
    });

    test('joins cash and multiple items', () async {
      final gift = await addReceivedGift(
        cashAmount: 125050,
        items: const [(type: 'haly', qty: 1), (type: 'janly', qty: 2)],
      );

      expect(formatGiftSummary(gift), '1,250.5 manat · haly · 2 janly');
    });

    test('returns empty text for zero cash and no items', () async {
      final gift = await addReceivedGift(cashAmount: 0);

      expect(formatGiftSummary(gift), '');
    });

    test('uses the USD unit suffix for USD cash', () async {
      final gift = await addReceivedGift(
        cashAmount: 100050,
        currency: 'USD',
      );

      expect(formatGiftSummary(gift), '1,000.5 USD');
    });
  });
}

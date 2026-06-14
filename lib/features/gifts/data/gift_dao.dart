import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A gift with its person's name and its non-cash line items.
class GiftWithDetails {
  final GiftRow gift;
  final String personName;
  final List<GiftItemRow> items;
  const GiftWithDetails({
    required this.gift,
    required this.personName,
    required this.items,
  });
}

/// A non-cash component to attach when adding a gift.
typedef GiftItemInput = ({String type, int qty});

/// Reads and writes the gift ledger (gifts + gift_items). Reciprocity is shown,
/// never computed: queries return full history both directions.
class GiftDao {
  final AppDatabase _db;
  GiftDao(this._db);

  Stream<List<GiftWithDetails>> watchRecentGifts(String direction) {
    final query = _db.select(_db.gifts).join([
      innerJoin(_db.people, _db.people.id.equalsExp(_db.gifts.personId)),
    ])
      ..where(_db.gifts.direction.equals(direction) &
          _db.gifts.isDeleted.equals(false))
      ..orderBy([
        OrderingTerm(expression: _db.gifts.giftDate, mode: OrderingMode.desc)
      ]);
    return _attachItems(query.watch());
  }

  Stream<List<GiftWithDetails>> watchPersonGifts(String personId) {
    final query = _db.select(_db.gifts).join([
      innerJoin(_db.people, _db.people.id.equalsExp(_db.gifts.personId)),
    ])
      ..where(_db.gifts.personId.equals(personId) &
          _db.gifts.isDeleted.equals(false))
      ..orderBy([
        OrderingTerm(expression: _db.gifts.giftDate, mode: OrderingMode.desc)
      ]);
    return _attachItems(query.watch());
  }

  Stream<List<GiftWithDetails>> _attachItems(
      Stream<List<TypedResult>> rows) {
    return rows.asyncMap((results) async {
      final base = [
        for (final r in results)
          (gift: r.readTable(_db.gifts), person: r.readTable(_db.people)),
      ];
      final ids = base.map((b) => b.gift.id).toList();
      final items = ids.isEmpty
          ? <GiftItemRow>[]
          : await (_db.select(_db.giftItems)..where((i) => i.giftId.isIn(ids)))
              .get();
      final byGift = <String, List<GiftItemRow>>{};
      for (final it in items) {
        (byGift[it.giftId] ??= []).add(it);
      }
      return [
        for (final b in base)
          GiftWithDetails(
            gift: b.gift,
            personName: b.person.fullName,
            items: byGift[b.gift.id] ?? const [],
          ),
      ];
    });
  }

  Future<String> addGift({
    required String personId,
    required String direction,
    String? eventId,
    String? occasion,
    int cashAmount = 0,
    String currency = 'TMT',
    required DateTime date,
    String? note,
    List<GiftItemInput> items = const [],
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.gifts).insert(GiftsCompanion.insert(
          id: id,
          personId: personId,
          direction: direction,
          giftDate: date,
          createdAt: now,
          updatedAt: now,
          eventId: Value(eventId),
          occasion: Value(occasion),
          cashAmount: Value(cashAmount),
          currency: Value(currency),
          note: Value(note),
        ));
    for (final it in items) {
      await _db.into(_db.giftItems).insert(GiftItemsCompanion.insert(
            id: _uuid.v4(),
            giftId: id,
            itemType: it.type,
            createdAt: now,
            quantity: Value(it.qty),
          ));
    }
    return id;
  }

  /// Soft-deletes a gift (drops it from every ledger query). Used by batch
  /// entry's undo and any future delete affordance.
  Future<void> softDeleteGift(String id) async {
    await (_db.update(_db.gifts)..where((g) => g.id.equals(id))).write(
      GiftsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Distinct gift item types the user has entered before — feeds the "recently
  /// used" chip tier in batch entry. Ordered newest-first by `createdAt`, which
  /// is second-resolution, so recency is best-effort across sessions and
  /// arbitrary within a single second. Dart-side distinct keeps it DB-agnostic.
  Future<List<String>> recentItemTypes({int limit = 12}) async {
    final rows = await (_db.select(_db.giftItems)
          ..orderBy([
            (i) =>
                OrderingTerm(expression: i.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
    final seen = <String>{};
    final out = <String>[];
    for (final r in rows) {
      if (seen.add(r.itemType)) out.add(r.itemType);
      if (out.length >= limit) break;
    }
    return out;
  }
}

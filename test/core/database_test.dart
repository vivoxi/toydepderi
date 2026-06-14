import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() async => db.close());

  test('seeds one household, one active toý, the event template and categories',
      () async {
    expect((await db.select(db.households).get()).length, 1);

    final toys = await db.select(db.toys).get();
    expect(toys.length, 1);
    expect(toys.single.isActive, isTrue);

    final events = await db.select(db.events).get();
    expect(events.length, 4);
    expect(
      events.map((e) => e.name),
      containsAll(['Gudaçylyk', 'Nika', 'Gelin toýy', 'Oglan öýi toýy']),
    );

    final categories = await db.select(db.budgetCategories).get();
    expect(categories.length, 7);
  });

  test('a gift carries cash plus several non-cash items', () async {
    final now = DateTime.now();
    await db.into(db.people).insert(PeopleCompanion.insert(
          id: 'p1',
          householdId: 'hh-default',
          fullName: 'Myrat kaka',
          createdAt: now,
          updatedAt: now,
        ));
    await db.into(db.gifts).insert(GiftsCompanion.insert(
          id: 'g1',
          personId: 'p1',
          direction: 'received',
          giftDate: now,
          createdAt: now,
          updatedAt: now,
          cashAmount: const Value(500000), // 5000.00 manat
        ));
    await db.into(db.giftItems).insert(GiftItemsCompanion.insert(
          id: 'i1',
          giftId: 'g1',
          itemType: 'haly',
          createdAt: now,
        ));
    await db.into(db.giftItems).insert(GiftItemsCompanion.insert(
          id: 'i2',
          giftId: 'g1',
          itemType: 'janly',
          createdAt: now,
          quantity: const Value(1),
        ));

    final gift = (await db.select(db.gifts).get()).single;
    expect(gift.cashAmount, 500000);
    expect(gift.direction, 'received');

    final items = await (db.select(db.giftItems)
          ..where((t) => t.giftId.equals('g1')))
        .get();
    expect(items.map((i) => i.itemType), containsAll(['haly', 'janly']));
  });

  test('a loan tracks repayments toward its balance', () async {
    final now = DateTime.now();
    await db.into(db.people).insert(PeopleCompanion.insert(
          id: 'p2',
          householdId: 'hh-default',
          fullName: 'Aman aga',
          createdAt: now,
          updatedAt: now,
        ));
    await db.into(db.loans).insert(LoansCompanion.insert(
          id: 'l1',
          personId: 'p2',
          amount: 1000000, // 10000.00 manat borrowed
          dateTaken: now,
          createdAt: now,
          updatedAt: now,
          toyId: const Value('toy-default'),
        ));
    await db.into(db.loanPayments).insert(LoanPaymentsCompanion.insert(
          id: 'lp1',
          loanId: 'l1',
          amount: 400000,
          paidDate: now,
          createdAt: now,
        ));

    final loan = (await db.select(db.loans).get()).single;
    final paid = (await db.select(db.loanPayments).get())
        .fold<int>(0, (sum, p) => sum + p.amount);
    expect(loan.amount - paid, 600000); // 6000.00 manat still owed
  });

  test('toys carry a nullable celebrationKind, null on the seeded toý',
      () async {
    final seeded =
        await (db.select(db.toys)..where((t) => t.id.equals('toy-default')))
            .getSingle();
    expect(seeded.celebrationKind, isNull);

    await (db.update(db.toys)..where((t) => t.id.equals('toy-default')))
        .write(const ToysCompanion(celebrationKind: Value('wedding')));
    final after =
        await (db.select(db.toys)..where((t) => t.id.equals('toy-default')))
            .getSingle();
    expect(after.celebrationKind, 'wedding');
  });
}

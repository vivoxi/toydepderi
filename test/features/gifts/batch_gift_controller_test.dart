import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/gifts/presentation/batch_gift_controller.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    addTearDown(container.dispose);
    // Ensure the seed (household + toý) is loaded before committing.
    await container.read(activeToyProvider.future);
  });

  BatchGiftController controller() =>
      container.read(batchGiftControllerProvider('received').notifier);

  test('commit auto-creates a new person and records the gift', () async {
    final c = controller();
    c.setEventId('evt-nika');
    await c.commit(
      personId: null,
      name: 'Täze Myhman',
      cashAmount: 50000,
      items: const [],
    );

    final state = container.read(batchGiftControllerProvider('received'));
    expect(state.session.length, 1);
    expect(state.session.first.personName, 'Täze Myhman');

    final ledger =
        await container.read(giftDaoProvider).watchRecentGifts('received').first;
    expect(ledger.length, 1);
    expect(ledger.single.gift.eventId, 'evt-nika');
    expect(ledger.single.gift.cashAmount, 50000);
  });

  test('commit reuses an existing personId without creating a duplicate',
      () async {
    final c = controller();
    final pid = await container
        .read(guestDaoProvider)
        .addPerson(householdId: 'hh-default', fullName: 'Bar Bolan');
    await c.commit(
      personId: pid,
      name: 'Bar Bolan',
      cashAmount: 10000,
      items: const [(type: 'haly', qty: 1)],
    );

    final people =
        await container.read(guestDaoProvider).watchPeople('hh-default').first;
    expect(people.where((p) => p.fullName == 'Bar Bolan').length, 1);
  });

  test('tally sums per currency and undo soft-deletes', () async {
    final c = controller();
    await c.commit(personId: null, name: 'A', cashAmount: 30000, items: const []);
    await c.commit(personId: null, name: 'B', cashAmount: 20000, items: const []);

    var state = container.read(batchGiftControllerProvider('received'));
    expect(state.count, 2);
    expect(state.totalsByCurrency['TMT'], 50000);

    final firstId = state.session.last.giftId; // 'A' (oldest)
    await c.undo(firstId);

    state = container.read(batchGiftControllerProvider('received'));
    expect(state.count, 1);
    expect(state.totalsByCurrency['TMT'], 20000);
    final ledger =
        await container.read(giftDaoProvider).watchRecentGifts('received').first;
    expect(ledger.length, 1);
  });
}

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';

// A "paid now" sale recorded against a contact (goodsOut + paidNow) is saved as
// a receivable, cash-settled, closed entry. The money already changed hands, so
// it must NOT show up in the contact's receivable total. These tests exercise
// the real DAO upsert (which runs the ledger recompute) and then read the real
// contactTotalReceivableProvider end-to-end against an in-memory database — the
// exact user-visible surface where a regression would inflate the balance.

/// Resolves settings immediately so SettingsNotifier's async load finishes
/// before container teardown (keeps the receivable in the default TMT currency).
class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettingsModel> getSettings() async => const AppSettingsModel();
  @override
  Stream<AppSettingsModel> watchSettings() =>
      const Stream<AppSettingsModel>.empty();
  @override
  Future<void> saveSettings(AppSettingsModel settings) async {}
}

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _insertContact(AppDatabase db, String id, DateTime now) {
  return db.into(db.contacts).insert(
        ContactsCompanion(
          id: Value(id),
          name: const Value('Aman'),
          type: const Value('both'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
}

Entry _saleEntry({
  required String id,
  required String contactId,
  required SettlementType settlement,
  required DateTime now,
  int amount = 10000,
}) {
  return Entry(
    id: id,
    contactId: contactId,
    entryType: EntryType.receivable,
    amount: amount,
    currency: 'TMT',
    rate: 20,
    amountTmt: amount,
    amountUsd: (amount / 20).round(),
    settlementType: settlement,
    entryDate: now,
    // Mirrors _saveEntry: cash settles immediately, otherwise it stays open.
    status: settlement == SettlementType.cash
        ? EntryStatus.closed
        : EntryStatus.open,
    createdAt: now,
    updatedAt: now,
  );
}

/// Warms up every stream the receivable provider depends on so their
/// AsyncValues hold data before we read the synchronous aggregate.
Future<void> _warmUp(ProviderContainer container, String contactId) async {
  await container.read(entriesByContactProvider(contactId).future);
  await container.read(paymentAllocationRowsProvider.future);
  await container.read(contactOpenCreditsProvider(contactId).future);
  await container.read(paymentsByContactProvider(contactId).future);
}

void main() {
  test(
    'goodsOut + paidNow does not inflate the contact receivable',
    () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
        ],
      );
      addTearDown(container.dispose);

      final now = DateTime(2026, 6, 12);
      await _insertContact(db, 'c1', now);

      await container.read(entriesDaoProvider).upsert(
            _saleEntry(
              id: 'e1',
              contactId: 'c1',
              settlement: SettlementType.cash,
              now: now,
            ),
          );

      // The ledger recompute must persist the cash sale as closed.
      final stored = await db.select(db.entries).getSingle();
      expect(stored.settlementType, 'cash');
      expect(stored.status, 'closed');

      await _warmUp(container, 'c1');

      expect(container.read(contactTotalReceivableProvider('c1')), 0);
    },
  );

  test(
    'a credit (due) sale still counts toward the contact receivable',
    () async {
      // Contrast case: proves the provider is genuinely reading the ledger and
      // not just returning 0 for every entry.
      final db = _memoryDb();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
        ],
      );
      addTearDown(container.dispose);

      final now = DateTime(2026, 6, 12);
      await _insertContact(db, 'c1', now);

      await container.read(entriesDaoProvider).upsert(
            _saleEntry(
              id: 'e1',
              contactId: 'c1',
              settlement: SettlementType.due,
              now: now,
              amount: 10000,
            ),
          );

      await _warmUp(container, 'c1');

      expect(container.read(contactTotalReceivableProvider('c1')), 10000);
    },
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/free_limits.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';

/// Gate-test harness: overrides the combined [transactionCountProvider] with a
/// fixed value so the cap logic is exercised without touching the real DAOs.
/// licenseProvider stays default (inactive/Free) so caps apply unless a trial
/// or grandfathered flag is supplied.
ProviderContainer gateContainer({
  int transactions = 0,
  bool grandfathered = false,
  TrialState? trial,
}) {
  final container = ProviderContainer(overrides: [
    transactionCountProvider.overrideWithValue(transactions),
    grandfatheredProvider.overrideWith((ref) => grandfathered),
    trialStateProvider.overrideWith((ref) => trial),
  ]);
  addTearDown(container.dispose);
  return container;
}

TrialState _activeTrial() => (
      plan: Plan.proTrial,
      expiresAt: DateTime.now().add(const Duration(days: 5)),
    );

void main() {
  group('transactionCountProvider', () {
    test('sums entries + payments + expenses + cash adjustments', () async {
      final container = ProviderContainer(overrides: [
        entriesCountProvider.overrideWith((ref) => Stream.value(100)),
        paymentsCountProvider.overrideWith((ref) => Stream.value(80)),
        expensesCountProvider.overrideWith((ref) => Stream.value(50)),
        cashAdjustmentsCountProvider.overrideWithValue(20),
      ]);
      addTearDown(container.dispose);

      await container.read(entriesCountProvider.future);
      await container.read(paymentsCountProvider.future);
      await container.read(expensesCountProvider.future);

      expect(container.read(transactionCountProvider), 250);
    });

    test('defaults to 0 while the count streams have not loaded', () {
      final container = ProviderContainer(overrides: [
        entriesCountProvider.overrideWith((ref) => const Stream.empty()),
        paymentsCountProvider.overrideWith((ref) => const Stream.empty()),
        expensesCountProvider.overrideWith((ref) => const Stream.empty()),
        cashAdjustmentsCountProvider.overrideWithValue(0),
      ]);
      addTearDown(container.dispose);

      expect(container.read(transactionCountProvider), 0);
    });
  });

  group('canAddTransactionProvider (and its ledger/expense aliases)', () {
    test('Free user AT the 300 cap is blocked', () {
      final container = gateContainer(transactions: kFreeMaxTransactions);
      expect(container.read(canAddTransactionProvider), false);
      expect(container.read(canAddLedgerRecordProvider), false);
      expect(container.read(canAddExpenseProvider), false);
    });

    test('Free user below the cap can add', () {
      final container = gateContainer(transactions: kFreeMaxTransactions - 1);
      expect(container.read(canAddTransactionProvider), true);
      expect(container.read(canAddLedgerRecordProvider), true);
      expect(container.read(canAddExpenseProvider), true);
    });

    test('grandfathered user over the cap can still add', () {
      final container = gateContainer(transactions: 99999, grandfathered: true);
      expect(container.read(canAddTransactionProvider), true);
      expect(container.read(canAddLedgerRecordProvider), true);
      expect(container.read(canAddExpenseProvider), true);
    });

    test('active trial over the cap can still add', () {
      final container = gateContainer(transactions: 99999, trial: _activeTrial());
      expect(container.read(canAddTransactionProvider), true);
    });
  });

  group('canAddContactProvider', () {
    test('always true — contacts are uncapped', () {
      expect(gateContainer(transactions: 99999).read(canAddContactProvider),
          true);
      expect(gateContainer(transactions: 0).read(canAddContactProvider), true);
    });
  });

  group('canUseKassaProvider', () {
    test('Kassa is free for everyone', () {
      expect(gateContainer().read(canUseKassaProvider), true);
      expect(gateContainer(grandfathered: true).read(canUseKassaProvider), true);
    });
  });

  group('canUseNotesProvider', () {
    test('plain Free user is blocked', () {
      expect(gateContainer().read(canUseNotesProvider), isFalse);
    });

    test('grandfathered user is allowed', () {
      expect(gateContainer(grandfathered: true).read(canUseNotesProvider),
          isTrue);
    });

    test('active trial user is allowed', () {
      expect(
          gateContainer(trial: _activeTrial()).read(canUseNotesProvider), isTrue);
    });
  });

  group('canUseAutoInsertProvider', () {
    test('plain Free user is blocked', () {
      expect(gateContainer().read(canUseAutoInsertProvider), isFalse);
    });

    test('grandfathered user is allowed', () {
      expect(gateContainer(grandfathered: true).read(canUseAutoInsertProvider),
          isTrue);
    });
  });
}

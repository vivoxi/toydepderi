import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/budget/presentation/budget_providers.dart';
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

  group('budgetTotalsProvider', () {
    test('sums planned amounts and expenses across categories', () async {
      final activeToy = await container.read(activeToyProvider.future);
      expect(activeToy?.id, 'toy-default');

      final budget = container.read(budgetDaoProvider);
      await budget.setPlanned('cat-toy-mekany', 1000000);
      await budget.setPlanned('cat-naharlar', 750000);
      await budget.addExpense(
        categoryId: 'cat-toy-mekany',
        amount: 250000,
        date: DateTime(2026, 10, 1),
      );
      await budget.addExpense(
        categoryId: 'cat-naharlar',
        amount: 125000,
        date: DateTime(2026, 10, 2),
      );
      await budget.addExpense(
        categoryId: 'cat-naharlar',
        amount: 50000,
        date: DateTime(2026, 10, 3),
      );

      await container.read(budgetCategoriesProvider.future);

      expect(
        container.read(budgetTotalsProvider),
        (planned: 1750000, spent: 425000),
      );
    });
  });

  group('loanOutstandingProvider', () {
    test('sums positive balances and excludes a fully repaid loan', () async {
      final activeToy = await container.read(activeToyProvider.future);
      expect(activeToy?.id, 'toy-default');

      final guests = container.read(guestDaoProvider);
      final personId = await guests.addPerson(
        householdId: 'hh-default',
        fullName: 'Döwlet aga',
      );
      final loans = container.read(loanDaoProvider);

      final firstLoan = await loans.addLoan(
        toyId: 'toy-default',
        personId: personId,
        amount: 1000000,
        dateTaken: DateTime(2026, 9, 1),
      );
      await loans.addPayment(
        loanId: firstLoan,
        amount: 250000,
        date: DateTime(2026, 10, 1),
      );

      final secondLoan = await loans.addLoan(
        toyId: 'toy-default',
        personId: personId,
        amount: 500000,
        dateTaken: DateTime(2026, 9, 2),
      );
      await loans.addPayment(
        loanId: secondLoan,
        amount: 100000,
        date: DateTime(2026, 10, 2),
      );

      final settledLoan = await loans.addLoan(
        toyId: 'toy-default',
        personId: personId,
        amount: 300000,
        dateTaken: DateTime(2026, 9, 3),
      );
      await loans.addPayment(
        loanId: settledLoan,
        amount: 300000,
        date: DateTime(2026, 10, 3),
      );

      final loanRows = await container.read(loansProvider.future);
      expect(
        loanRows.firstWhere((loan) => loan.loan.id == settledLoan).balance,
        0,
      );
      expect(container.read(loanOutstandingProvider), 1150000);
    });
  });
}

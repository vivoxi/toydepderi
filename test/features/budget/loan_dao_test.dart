import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/budget/data/loan_dao.dart';
import 'package:toy_depderi/features/guests/data/guest_dao.dart';

void main() {
  late AppDatabase db;
  late LoanDao loans;
  late GuestDao guests;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    loans = LoanDao(db);
    guests = GuestDao(db);
  });
  tearDown(() async => db.close());

  test('a loan reports its lender and full balance before any payment',
      () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Döwlet aga');
    await loans.addLoan(
      toyId: 'toy-default',
      personId: personId,
      amount: 1000000,
      dateTaken: DateTime(2026, 9, 1),
    );

    final all = await loans.watchLoans('toy-default').first;
    expect(all.length, 1);
    expect(all.single.personName, 'Döwlet aga');
    expect(all.single.paid, 0);
    expect(all.single.balance, 1000000);
    expect(all.single.isSettled, isFalse);
  });

  test('payments reduce the balance and settle the loan', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Bahar eje');
    final loanId = await loans.addLoan(
      toyId: 'toy-default',
      personId: personId,
      amount: 500000,
      dateTaken: DateTime(2026, 9, 1),
    );

    await loans.addPayment(
        loanId: loanId, amount: 200000, date: DateTime(2026, 10, 1));
    var all = await loans.watchLoans('toy-default').first;
    expect(all.single.paid, 200000);
    expect(all.single.balance, 300000);
    expect(all.single.isSettled, isFalse);

    await loans.addPayment(
        loanId: loanId, amount: 300000, date: DateTime(2026, 11, 1));
    all = await loans.watchLoans('toy-default').first;
    expect(all.single.paid, 500000);
    expect(all.single.balance, 0);
    expect(all.single.isSettled, isTrue);
  });

  test('loans are scoped to their toý', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Kemal');
    await loans.addLoan(
      toyId: 'toy-default',
      personId: personId,
      amount: 100000,
      dateTaken: DateTime(2026, 9, 1),
    );

    expect((await loans.watchLoans('toy-default').first).length, 1);
    expect((await loans.watchLoans('toy-other').first).length, 0);
  });
}

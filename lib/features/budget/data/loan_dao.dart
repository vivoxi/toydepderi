import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A loan with its lender's name and outstanding balance (amount − Σ payments).
class LoanWithBalance {
  final LoanRow loan;
  final String personName;
  final int paid;
  const LoanWithBalance({
    required this.loan,
    required this.personName,
    required this.paid,
  });

  int get balance => loan.amount - paid;
  bool get isSettled => balance <= 0;
}

/// Reads/writes toý-financing loans and their repayments. Separate from gifts
/// by design — a loan is a debt with a balance, not social reciprocity.
class LoanDao {
  final AppDatabase _db;
  LoanDao(this._db);

  Stream<List<LoanWithBalance>> watchLoans(String toyId) {
    final paid = _db.loanPayments.amount.sum();
    final query = _db.select(_db.loans).join([
      innerJoin(_db.people, _db.people.id.equalsExp(_db.loans.personId)),
      leftOuterJoin(
        _db.loanPayments,
        _db.loanPayments.loanId.equalsExp(_db.loans.id),
      ),
    ])
      ..where(_db.loans.isDeleted.equals(false) &
          _db.loans.toyId.equals(toyId))
      ..addColumns([paid])
      ..groupBy([_db.loans.id])
      ..orderBy([
        OrderingTerm(expression: _db.loans.dateTaken, mode: OrderingMode.desc),
      ]);

    return query.watch().map((rows) => [
          for (final r in rows)
            LoanWithBalance(
              loan: r.readTable(_db.loans),
              personName: r.readTable(_db.people).fullName,
              paid: r.read(paid) ?? 0,
            ),
        ]);
  }

  Future<String> addLoan({
    required String toyId,
    required String personId,
    required int amount,
    String currency = 'TMT',
    String direction = 'borrowed',
    required DateTime dateTaken,
    DateTime? dueDate,
    String? note,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.loans).insert(LoansCompanion.insert(
          id: id,
          personId: personId,
          amount: amount,
          dateTaken: dateTaken,
          createdAt: now,
          updatedAt: now,
          toyId: Value(toyId),
          currency: Value(currency),
          direction: Value(direction),
          dueDate: Value(dueDate),
          note: Value(note),
        ));
    return id;
  }

  Future<void> addPayment({
    required String loanId,
    required int amount,
    required DateTime date,
    String? note,
  }) async {
    await _db.into(_db.loanPayments).insert(LoanPaymentsCompanion.insert(
          id: _uuid.v4(),
          loanId: loanId,
          amount: amount,
          paidDate: date,
          createdAt: DateTime.now(),
          note: Value(note),
        ));
  }
}

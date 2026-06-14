import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/payments/data/credit_balances_repository.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_apply_service.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_type.dart';
import 'package:uuid/uuid.dart';

part 'credit_balances_dao.g.dart';

@DriftAccessor(tables: [CreditBalances])
class CreditBalancesDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$CreditBalancesDaoImplMixin
    implements CreditBalancesRepository {
  CreditBalancesDaoImpl(super.db);

  @override
  Stream<List<CreditBalance>> watchOpenByContact(String contactId) {
    return (select(creditBalances)
          ..where(
            (cb) =>
                cb.contactId.equals(contactId) &
                cb.status.equals(CreditBalanceStatus.open.name),
          ))
        .watch()
        .map((rows) => rows.map(_rowToCreditBalance).toList());
  }

  @override
  Future<List<CreditBalance>> getOpenByContact(String contactId) async {
    final rows = await (select(creditBalances)
          ..where(
            (cb) =>
                cb.contactId.equals(contactId) &
                cb.status.equals(CreditBalanceStatus.open.name),
          ))
        .get();
    return rows.map(_rowToCreditBalance).toList();
  }

  @override
  Future<void> updateRemainingAmount(
    String id,
    int remaining,
    CreditBalanceStatus newStatus,
  ) async {
    await (update(creditBalances)..where((cb) => cb.id.equals(id))).write(
      CreditBalancesCompanion(
        remainingAmount: Value(remaining),
        status: Value(newStatus.name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<CreditApplyResult> applyToEntry({
    required CreditBalance credit,
    required Entry entry,
    double? exchangeRate,
  }) async {
    final result = CreditBalanceApplyService().apply(
      credit: credit,
      entry: entry,
      exchangeRate: exchangeRate,
    );
    final now = DateTime.now();

    await attachedDatabase.transaction(() async {
      await (update(creditBalances)..where((cb) => cb.id.equals(credit.id)))
          .write(
        CreditBalancesCompanion(
          remainingAmount: Value(result.updatedCredit.remainingAmount),
          status: Value(result.updatedCredit.status.name),
          updatedAt: Value(now),
        ),
      );
      await attachedDatabase
          .into(attachedDatabase.paymentAllocations)
          .insertOnConflictUpdate(
            PaymentAllocationsCompanion(
              id: Value(const Uuid().v4()),
              paymentId: Value(credit.sourcePaymentId),
              entryId: Value(entry.id),
              appliedAmountEntryCurrency: Value(
                result.appliedAmountEntryCurrency,
              ),
              appliedAmountTmt: Value(result.appliedAmountTmt),
              appliedAmountUsd: Value(result.appliedAmountUsd),
              appliedRate: Value(result.appliedRate),
              createdAt: Value(now),
            ),
          );
      await (attachedDatabase.update(attachedDatabase.entries)
            ..where((row) => row.id.equals(entry.id)))
          .write(
        EntriesCompanion(
          status: Value(result.updatedEntry.status.name),
          updatedAt: Value(now),
        ),
      );
    });

    return result;
  }

  @override
  Future<void> upsert(CreditBalance creditBalance) async {
    await into(creditBalances)
        .insertOnConflictUpdate(_creditBalanceToCompanion(creditBalance));
  }

  // ── Mapping helpers ────────────────────────────────────────────────────────

  CreditBalance _rowToCreditBalance(CreditBalanceRow row) {
    return CreditBalance(
      id: row.id,
      contactId: row.contactId,
      sourcePaymentId: row.sourcePaymentId,
      currency: row.currency,
      rate: row.rate,
      originalAmount: row.originalAmount,
      remainingAmount: row.remainingAmount,
      amountTmt: row.amountTmt,
      amountUsd: row.amountUsd,
      creditType: CreditBalanceType.values.byName(row.creditType),
      status: CreditBalanceStatus.values.byName(row.status),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  CreditBalancesCompanion _creditBalanceToCompanion(CreditBalance cb) {
    return CreditBalancesCompanion(
      id: Value(cb.id),
      contactId: Value(cb.contactId),
      sourcePaymentId: Value(cb.sourcePaymentId),
      currency: Value(cb.currency),
      rate: Value(cb.rate),
      originalAmount: Value(cb.originalAmount),
      remainingAmount: Value(cb.remainingAmount),
      amountTmt: Value(cb.amountTmt),
      amountUsd: Value(cb.amountUsd),
      creditType: Value(cb.creditType.name),
      status: Value(cb.status.name),
      createdAt: Value(cb.createdAt),
      updatedAt: Value(cb.updatedAt),
    );
  }
}

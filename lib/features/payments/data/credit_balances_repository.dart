import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_apply_service.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';

abstract class CreditBalancesRepository {
  Stream<List<CreditBalance>> watchOpenByContact(String contactId);
  Future<List<CreditBalance>> getOpenByContact(String contactId);
  Future<void> updateRemainingAmount(
    String id,
    int remaining,
    CreditBalanceStatus newStatus,
  );
  Future<CreditApplyResult> applyToEntry({
    required CreditBalance credit,
    required Entry entry,
    double? exchangeRate,
  });
  Future<void> upsert(CreditBalance creditBalance);
}

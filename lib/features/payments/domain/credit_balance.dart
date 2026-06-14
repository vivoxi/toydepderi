import 'package:freezed_annotation/freezed_annotation.dart';
import 'credit_balance_status.dart';
import 'credit_balance_type.dart';

part 'credit_balance.freezed.dart';

@freezed
class CreditBalance with _$CreditBalance {
  const factory CreditBalance({
    required String id,
    required String contactId,
    required String sourcePaymentId,
    required String currency,
    required double rate,
    required int originalAmount,
    required int remainingAmount,
    required int amountTmt,
    required int amountUsd,
    required CreditBalanceType creditType,
    required CreditBalanceStatus status,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CreditBalance;
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_allocation.freezed.dart';

@freezed
class PaymentAllocation with _$PaymentAllocation {
  const factory PaymentAllocation({
    required String id,
    required String paymentId,
    required String entryId,
    required int appliedAmountEntryCurrency,
    required int appliedAmountTmt,
    required int appliedAmountUsd,
    required double appliedRate,
    required DateTime createdAt,
  }) = _PaymentAllocation;
}

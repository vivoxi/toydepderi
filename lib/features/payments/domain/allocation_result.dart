import 'package:freezed_annotation/freezed_annotation.dart';
import '../../entries/domain/entry.dart';
import 'payment_allocation.dart';
import 'credit_balance.dart';

part 'allocation_result.freezed.dart';

@freezed
class AllocationResult with _$AllocationResult {
  const factory AllocationResult({
    required List<PaymentAllocation> allocations,
    required List<Entry> updatedEntries,
    CreditBalance? newCreditBalance,
  }) = _AllocationResult;
}

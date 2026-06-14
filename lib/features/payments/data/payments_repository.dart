import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation.dart';

abstract class PaymentsRepository {
  Future<void> savePaymentWithAllocations({
    required Payment payment,
    required List<PaymentAllocation> allocations,
    CreditBalance? newCreditBalance,
    required List<Entry> updatedEntries,
  });
  Future<void> updatePayment(Payment payment);
  Stream<List<Payment>> watchAll();
  Stream<List<Payment>> watchByContact(String contactId);
  Stream<List<Payment>> watchRecent(int limit);
  Stream<List<Payment>> watchDeleted();
  Stream<int> watchActiveCount();
  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<void> permanentDelete(String id);
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/data/entries_repository.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/payments/domain/allocation_result.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation.dart';
import 'package:toy_depderi/features/payments/domain/payment_allocation_service.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';

final paymentAllocationRowsProvider =
    StreamProvider<List<PaymentAllocationRow>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.paymentAllocations).watch();
});

/// Payments stream for a specific contact.
final paymentsByContactProvider =
    StreamProvider.family<List<Payment>, String>((ref, contactId) {
  return ref.watch(paymentsDaoProvider).watchByContact(contactId);
});

/// Runs PaymentAllocationService.allocate() and returns the result.
/// Called synchronously in the screen — no Riverpod state needed here.
AllocationResult computeAllocation({
  required Payment payment,
  required List<Entry> openEntries,
}) {
  return PaymentAllocationService().allocate(
    payment: payment,
    openEntries: openEntries,
  );
}

Future<List<Entry>> getOutstandingOpenEntries({
  required EntriesRepository entriesRepository,
  required AppDatabase db,
  required String contactId,
}) async {
  final entries = await entriesRepository.getOpenByContact(contactId);
  if (entries.isEmpty) {
    return const [];
  }

  final entryIds = entries.map((entry) => entry.id).toList(growable: false);
  final allocationRows = await (db.select(db.paymentAllocations)
        ..where((row) => row.entryId.isIn(entryIds)))
      .get();

  return resolveOutstandingEntriesFromRows(
    entries: entries,
    allocationRows: allocationRows,
  );
}

/// Async notifier that persists the payment + allocations atomically.
class SavePaymentNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> save({
    required Payment payment,
    required List<PaymentAllocation> allocations,
    required List<Entry> updatedEntries,
    CreditBalance? newCreditBalance,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(paymentsDaoProvider).savePaymentWithAllocations(
            payment: payment,
            allocations: allocations,
            updatedEntries: updatedEntries,
            newCreditBalance: newCreditBalance,
          ),
    );
    return !state.hasError;
  }
}

final savePaymentProvider =
    AsyncNotifierProvider<SavePaymentNotifier, void>(SavePaymentNotifier.new);

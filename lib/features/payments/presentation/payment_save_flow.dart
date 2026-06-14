import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/presentation/allocation_preview_screen.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';

enum PaymentFlowStatus { saved, cancelled, failed }

class PaymentFlowResult {
  final PaymentFlowStatus status;
  final String? error;
  const PaymentFlowResult(this.status, [this.error]);
}

/// Shared "save a new payment" flow used by both the payment form and the
/// non-cash settlement sheet. Allocates the payment against the contact's open
/// entries (FIFO), then saves directly unless the payment crosses zero and
/// creates a credit balance. Only that overpayment case needs confirmation.
/// The caller is responsible for spinner state, success/cancel UI (snackbar,
/// pop) and any capture-linking, based on the returned status.
Future<PaymentFlowResult> runNewPaymentSaveFlow({
  required BuildContext context,
  required WidgetRef ref,
  required Payment payment,
}) async {
  final openEntries = await getOutstandingOpenEntries(
    entriesRepository: ref.read(entriesDaoProvider),
    db: ref.read(appDatabaseProvider),
    contactId: payment.contactId,
  );

  final allocationResult = computeAllocation(
    payment: payment,
    openEntries: openEntries,
  );

  final needsPreview = allocationResult.newCreditBalance != null;

  if (!needsPreview && allocationResult.updatedEntries.isNotEmpty) {
    final saved = await ref.read(savePaymentProvider.notifier).save(
          payment: payment,
          allocations: allocationResult.allocations,
          updatedEntries: allocationResult.updatedEntries,
          newCreditBalance: null,
        );
    if (!saved) {
      return PaymentFlowResult(
        PaymentFlowStatus.failed,
        ref.read(savePaymentProvider).error?.toString(),
      );
    }
    return const PaymentFlowResult(PaymentFlowStatus.saved);
  }

  if (!context.mounted) {
    return const PaymentFlowResult(PaymentFlowStatus.cancelled);
  }

  final confirmed = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => AllocationPreviewScreen(
        payment: payment,
        result: allocationResult,
        originalEntries: openEntries,
      ),
    ),
  );

  return PaymentFlowResult(
    confirmed == true ? PaymentFlowStatus.saved : PaymentFlowStatus.cancelled,
  );
}

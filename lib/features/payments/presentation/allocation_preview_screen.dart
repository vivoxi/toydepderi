import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/hsp_status_chip.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/payments/domain/allocation_result.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';

/// Shows a preview of the allocation about to be saved.
/// Receives the fully computed [AllocationResult] so it never re-computes.
class AllocationPreviewScreen extends ConsumerWidget {
  final Payment payment;
  final AllocationResult result;
  final List<Entry> originalEntries; // original entries BEFORE status update

  const AllocationPreviewScreen({
    super.key,
    required this.payment,
    required this.result,
    required this.originalEntries,
  });

  static final _dateFmt = DateFormat('dd.MM.yyyy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final currencyService = CurrencyService();
    final saveState = ref.watch(savePaymentProvider);
    final isSaving = saveState.isLoading;

    // Compute coverage
    final paymentAmount = payment.amount;
    final totalAllocated = result.allocations.fold<int>(
      0,
      (sum, a) => sum + a.appliedAmountEntryCurrency,
    );
    final coverPct =
        paymentAmount > 0 ? (totalAllocated / paymentAmount * 100).round() : 0;
    final isReceived = payment.direction == PaymentDirection.received;
    final dirLabel = isReceived ? l.paymentReceivedTitle : l.paymentSentTitle;
    final signPrefix = isReceived ? '+' : '−';
    final amountDisplay = currencyService.formatAmount(
      paymentAmount,
      payment.currency,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ── App bar ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.text),
                    tooltip: l.back,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  Text(
                    l.allocationPreview,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),

            // ── Scrollable content ───────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                children: [
                  // ── Payment summary (dark hero card) ───────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.dark,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.onDarkTint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isReceived
                                    ? Icons.call_received_rounded
                                    : Icons.call_made_rounded,
                                size: 18,
                                color: isReceived
                                    ? AppColors.onDarkPos
                                    : AppColors.onDarkNeg,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dirLabel,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.onDark2,
                                    ),
                                  ),
                                  Text(
                                    _dateFmt.format(payment.paymentDate),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '$signPrefix$amountDisplay',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isReceived
                                ? AppColors.onDarkPos
                                : AppColors.onDarkNeg,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ── Coverage bar ───────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.divider, width: 1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l.allocationCovered,
                              style: AppTextStyles.caption,
                            ),
                            Text(
                              '$coverPct% · ${currencyService.formatAmount(totalAllocated, payment.currency)} / ${currencyService.formatAmount(paymentAmount, payment.currency)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: SizedBox(
                            height: 8,
                            child: Stack(
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    color: AppColors.divider,
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: (coverPct / 100).clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          Color(0xFF0FCFA0),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Allocation list header ─────────────────────────────
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 8),
                    child: Text(
                      l.allocationApplied,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text3,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),

                  // ── Allocation cards ───────────────────────────────────
                  ...result.updatedEntries.asMap().entries.map((mapEntry) {
                    final idx = mapEntry.key;
                    final updated = mapEntry.value;
                    final original =
                        originalEntries.firstWhere((e) => e.id == updated.id);
                    final allocation = result.allocations[idx];
                    final applied = allocation.appliedAmountEntryCurrency;
                    final remaining = updated.amount - applied;

                    final beforeStatus = _entryStatusToHsp(original.status);
                    final afterStatus = _entryStatusToHsp(updated.status);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: AppColors.divider, width: 1),
                        ),
                        child: Column(
                          children: [
                            // Entry info + applied amount
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l.allocationEntryNumber(idx + 1),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${_dateFmt.format(original.entryDate)} · ${l.total} ${currencyService.formatAmount(original.amount, original.currency)}',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '−${currencyService.formatAmount(applied, payment.currency)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                    color: AppColors.negativeOn,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Status transition row
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  HspStatusChip(status: beforeStatus),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: AppColors.text3,
                                  ),
                                  const SizedBox(width: 8),
                                  HspStatusChip(status: afterStatus),
                                  if (updated.status ==
                                      EntryStatus.partial) ...[
                                    const Spacer(),
                                    Text(
                                      '${l.remainingLabel}: ${currencyService.formatAmount(remaining, original.currency)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text2,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // ── Credit balance info ────────────────────────────────
                  if (result.newCreditBalance != null) ...[
                    const SizedBox(height: 6),
                    _CreditBalanceCard(
                      credit: result.newCreditBalance!,
                      l: l,
                      currencyService: currencyService,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),

      // ── Sticky footer ──────────────────────────────────────────────────
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Color(0x0F071512),
              offset: Offset(0, -4),
              blurRadius: 16,
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                // Back (ghost) button
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.text2,
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        l.back,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Confirm button
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : () => _confirm(context, ref),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withAlpha(120),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_rounded, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  l.confirmAndSave,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    if (!ref.read(canAddLedgerRecordProvider)) {
      await showUpgradeSheet(
        context,
        ref,
        reason: l10n.upgradeFreeLimitReached,
      );
      return;
    }

    final saved = await ref.read(savePaymentProvider.notifier).save(
          payment: payment,
          allocations: result.allocations,
          updatedEntries: result.updatedEntries,
          newCreditBalance: result.newCreditBalance,
        );

    if (!context.mounted) return;
    if (!saved) {
      final error = ref.read(savePaymentProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.genericError(error.toString()))),
      );
      return;
    }
    // Pop the preview and the add-payment screen (two levels)
    final navigator = Navigator.of(context);
    navigator.pop(true); // pop preview → signals success to payment screen
  }

  HspStatus _entryStatusToHsp(EntryStatus status) {
    return switch (status) {
      EntryStatus.open => HspStatus.open,
      EntryStatus.partial => HspStatus.partial,
      EntryStatus.closed => HspStatus.closed,
      EntryStatus.overpaid => HspStatus.closed,
    };
  }
}

// ── Credit balance info card ────────────────────────────────────────────────

class _CreditBalanceCard extends StatelessWidget {
  final CreditBalance credit;
  final AppLocalizations l;
  final CurrencyService currencyService;

  const _CreditBalanceCard({
    required this.credit,
    required this.l,
    required this.currencyService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.infoSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const HspIconBox(
            icon: Icons.auto_awesome_rounded,
            variant: HspIconBoxVariant.info,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.overpaymentTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.infoOn,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.overpaymentCreditMessage(
                    currencyService.formatAmount(
                      credit.remainingAmount,
                      credit.currency,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.infoOn.withAlpha(217),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

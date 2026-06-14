import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';

/// Shows a channel-aware upgrade sheet explaining Pro features and blocking
/// the add action. The sheet content branches on [DistributionChannel]:
/// - directTm: show activation code + contact-to-upgrade CTA
/// - playTmConsumption: show activation code + continue-free (NO purchase CTAs)
/// - globalIap: neutral Pro copy (fallback; IAP not implemented)
Future<void> showUpgradeSheet(
  BuildContext context,
  WidgetRef ref, {
  required String reason,
}) async {
  final runtimeConfig = ref.read(runtimeConfigProvider);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _UpgradeSheetContent(
      reason: reason,
      channel: runtimeConfig.distributionChannel,
    ),
  );
}

class _UpgradeSheetContent extends StatelessWidget {
  final String reason;
  final DistributionChannel channel;

  const _UpgradeSheetContent({
    required this.reason,
    required this.channel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      child: Container(
        color: AppColors.surface,
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              l10n.upgradeTitle,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 8),

            // Reason
            Text(
              reason,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.text2,
              ),
            ),
            const SizedBox(height: 20),

            // Price (only on the direct-TM channel, where payment is allowed)
            if (channel == DistributionChannel.directTm) ...[
              Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    l10n.proPrice,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],

            // Pro feature list
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProFeatureLine(text: l10n.proFeatureUnlimited),
                  _ProFeatureLine(text: l10n.proFeatureExpenses),
                  _ProFeatureLine(text: l10n.proFeatureSharing),
                  _ProFeatureLine(text: l10n.proFeatureCloud),
                  _ProFeatureLine(text: l10n.proFeatureAi),
                  _ProFeatureLine(text: l10n.proFeatureAutoInsert),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Actions based on channel
            if (channel == DistributionChannel.directTm) ...[
              // directTm: show contact + activation code buttons
              _ActionButton(
                label: l10n.upgradeContactToActivate,
                onPressed: () {
                  context.pop();
                  context.push('/license');
                },
              ),
              const SizedBox(height: 12),
              _ActionButton(
                label: l10n.upgradeHaveCode,
                variant: _ActionButtonVariant.secondary,
                onPressed: () {
                  context.pop();
                  context.push('/license');
                },
              ),
            ] else ...[
              // playTmConsumption & globalIap: show activation code + continue free
              // (NO purchase CTAs, no pricing, no external payment references)
              _ActionButton(
                label: l10n.upgradeHaveCode,
                onPressed: () {
                  context.pop();
                  context.push('/license');
                },
              ),
              const SizedBox(height: 12),
              _ActionButton(
                label: l10n.upgradeContinueFree,
                variant: _ActionButtonVariant.secondary,
                onPressed: () => context.pop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProFeatureLine extends StatelessWidget {
  final String text;
  const _ProFeatureLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _ActionButtonVariant { primary, secondary }

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final _ActionButtonVariant variant;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.variant = _ActionButtonVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == _ActionButtonVariant.primary;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isPrimary ? AppColors.primary : AppColors.surfaceSoft,
          foregroundColor: isPrimary ? Colors.white : AppColors.text,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isPrimary
                ? BorderSide.none
                : BorderSide(
                    color: isPrimary ? Colors.transparent : AppColors.divider,
                    width: 1),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Helper to guard add actions: show upgrade sheet if cap is exceeded,
/// otherwise navigate to the target route.
Future<void> guardedAdd(
  BuildContext context,
  WidgetRef ref, {
  required bool canAdd,
  required String route,
  required String reason,
}) async {
  if (!canAdd) {
    await showUpgradeSheet(context, ref, reason: reason);
    return;
  }

  if (context.mounted) {
    context.push(route);
  }
}

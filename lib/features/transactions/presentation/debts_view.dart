import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/amount_display_widget.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

/// "Algy-bergi" sub-tab: every contact with an open balance, biggest exposure
/// first (provider order). Tapping opens the contact, where payments live.
class DebtsView extends ConsumerWidget {
  const DebtsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final items = ref.watch(contactBalanceItemsProvider);
    final currency = ref.watch(settingsProvider).displayCurrency;

    if (items.isEmpty) {
      return EmptyStateWidget(message: l.emptyEntries);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final item = items[i];
        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => context.push('/app/contacts/${item.contact.id}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                HspAvatar(name: item.contact.name, size: HspAvatarSize.md, tone: item.contact.id.hashCode),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(item.contact.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (item.receivable > 0)
                      AmountDisplayWidget(amount: item.receivable, currency: currency,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    if (item.payable > 0)
                      AmountDisplayWidget(amount: item.payable, currency: currency,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.negativeOn)),
                  ],
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: AppColors.text3, size: 20),
              ]),
            ),
          ),
        );
      },
    );
  }
}

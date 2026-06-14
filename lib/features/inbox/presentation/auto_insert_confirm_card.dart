import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/inbox/presentation/auto_insert_provider.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_providers.dart';

class AutoInsertConfirmCard extends ConsumerWidget {
  const AutoInsertConfirmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final pendingCaptures =
        ref.watch(pendingCapturesProvider).valueOrNull ?? const [];
    final voiceCaptures =
        pendingCaptures.where((capture) => capture.kind == 'voice').toList();
    final canUse = ref.watch(canUseAutoInsertProvider);
    final configured = ref.watch(autoInsertConfiguredProvider);
    final online = ref.watch(autoInsertOnlineProvider).valueOrNull ?? false;
    final autoInsert = ref.watch(autoInsertProvider);
    final available = configured && online;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.autoInsertButton,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l.proFeatureAutoInsert),
            if (!configured) ...[
              const SizedBox(height: 6),
              Text(
                l.autoInsertNotConfigured,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (!online) ...[
              const SizedBox(height: 6),
              Text(
                l.autoInsertNoNetwork,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: voiceCaptures.isEmpty || canUse && !available
                    ? null
                    : () => _parseAll(context, ref, voiceCaptures),
                icon: autoInsert.parsingAll
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.playlist_add_check_rounded),
                label: Text(l.autoInsertParseAll),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _parseAll(
    BuildContext context,
    WidgetRef ref,
    List<QuickCaptureRow> captures,
  ) async {
    final l = AppLocalizations.of(context)!;
    if (!ref.read(canUseAutoInsertProvider)) {
      await showUpgradeSheet(context, ref, reason: l.proFeatureAutoInsert);
      return;
    }

    await ref.read(autoInsertProvider.notifier).parseAll(
          captures,
        );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_screen.dart';
import 'package:toy_depderi/features/transactions/presentation/debts_view.dart';

enum HasaplarTab { debts, kassa }

final hasaplarTabProvider =
    StateProvider<HasaplarTab>((_) => HasaplarTab.debts);

/// "Hasaplar" tab: one screen, two sub-views. Debts is the default; the kassa
/// sub-view embeds [KassaView], which renders its own locked state for free
/// users. [initialTab] deep-links a sub-tab (e.g. /app/transactions?tab=kassa).
class HasaplarScreen extends ConsumerStatefulWidget {
  final String? initialTab;
  const HasaplarScreen({super.key, this.initialTab});

  @override
  ConsumerState<HasaplarScreen> createState() => _HasaplarScreenState();
}

class _HasaplarScreenState extends ConsumerState<HasaplarScreen> {
  @override
  void initState() {
    super.initState();
    final target = switch (widget.initialTab) {
      'kassa' => HasaplarTab.kassa,
      'debts' => HasaplarTab.debts,
      'movements' => HasaplarTab.debts,
      _ => null,
    };
    if (target != null) {
      // Set after the first frame to avoid modifying a provider during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(hasaplarTabProvider.notifier).state = target;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tab = ref.watch(hasaplarTabProvider);
    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: HspSegmented<HasaplarTab>(
              value: tab,
              options: [
                (HasaplarTab.debts, l.hasaplarTabDebts),
                (HasaplarTab.kassa, l.kassa),
              ],
              onChanged: (v) =>
                  ref.read(hasaplarTabProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: switch (tab) {
              HasaplarTab.debts => const DebtsView(),
              HasaplarTab.kassa => const KassaView(),
            },
          ),
        ]),
      ),
    );
  }
}

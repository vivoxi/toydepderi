import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/setup/data/setup_service.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// First-launch picker: choose the celebration to configure the active toý.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  String _groupTitle(AppLocalizations l10n, CelebrationGroup group) {
    switch (group) {
      case CelebrationGroup.toylar:
        return l10n.setupGroupToylar;
      case CelebrationGroup.dini:
        return l10n.setupGroupDini;
      case CelebrationGroup.beyleki:
        return l10n.setupGroupOther;
    }
  }

  Future<void> _choose(
      BuildContext context, WidgetRef ref, CelebrationPreset preset) async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;
    await ref
        .read(setupServiceProvider)
        .applyPreset(toyId: toy.id, preset: preset);
    if (context.mounted) context.go('/app/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(l10n.setupTitle, style: AppTextStyles.title),
            const SizedBox(height: 4),
            Text(
              l10n.setupSubtitle,
              style: const TextStyle(fontSize: 14, color: AppColors.text3),
            ),
            const SizedBox(height: 20),
            for (final group in CelebrationGroup.values) ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
                child: Text(
                  _groupTitle(l10n, group).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text3,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              for (final preset
                  in celebrationPresets.where((p) => p.group == group))
                _PresetRow(
                  preset: preset,
                  onTap: () => _choose(context, ref, preset),
                ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  final CelebrationPreset preset;
  final VoidCallback onTap;
  const _PresetRow({required this.preset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subtitle = preset.events.length > 1
        ? l10n.setupEventsCount(preset.events.length)
        : l10n.setupSingleDay;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(preset.name, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.text3)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}

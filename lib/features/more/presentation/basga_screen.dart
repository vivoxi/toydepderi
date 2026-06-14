import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/features/guests/presentation/people_screen.dart';
import 'package:toy_depderi/features/tasks/presentation/task_providers.dart';
import 'package:toy_depderi/features/tasks/presentation/tasks_screen.dart';

/// Başga — the catch-all hub: checklist, people, invitation cards, and a way
/// into Settings (which itself holds backup, license and the rest).
class BasgaScreen extends ConsumerWidget {
  const BasgaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final counts = ref.watch(taskCountsProvider);
    final taskSubtitle =
        counts.total > 0 ? '${counts.done}/${counts.total} ýerine ýetirildi' : null;

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const Text('Başga', style: AppTextStyles.title),
            const SizedBox(height: 16),
            _CardGroup(children: [
              _NavRow(
                icon: Icons.checklist_rounded,
                variant: HspIconBoxVariant.primary,
                label: 'Işler',
                subtitle: taskSubtitle,
                onTap: () => _push(context, const TasksScreen()),
              ),
              const _Divider(),
              _NavRow(
                icon: Icons.people_alt_outlined,
                variant: HspIconBoxVariant.info,
                label: 'Adamlar',
                onTap: () => _push(context, const PeopleScreen()),
              ),
              const _Divider(),
              const _NavRow(
                icon: Icons.mail_outline_rounded,
                variant: HspIconBoxVariant.warning,
                label: 'Çakylyk kartlary',
                trailingText: 'Tiz wagtda',
              ),
            ]),
            const SizedBox(height: 20),
            _CardGroup(children: [
              _NavRow(
                icon: Icons.settings_outlined,
                variant: HspIconBoxVariant.primary,
                label: l10n.settings,
                subtitle: 'Ätiýaçlyk nusga, ygtyýarnama, dil',
                onTap: () => context.push('/app/settings'),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _CardGroup extends StatelessWidget {
  final List<Widget> children;
  const _CardGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, thickness: 0.5, color: AppColors.divider),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final HspIconBoxVariant variant;
  final String label;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback? onTap;

  const _NavRow({
    required this.icon,
    required this.variant,
    required this.label,
    this.subtitle,
    this.trailingText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            HspIconBox(icon: icon, variant: variant, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.bodyStrong),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.text3)),
                  ],
                ],
              ),
            ),
            if (trailingText != null)
              Text(trailingText!,
                  style:
                      AppTextStyles.caption.copyWith(color: AppColors.text3))
            else if (onTap != null)
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}

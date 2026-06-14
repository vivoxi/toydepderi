import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/services/backup_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';
import 'package:toy_depderi/features/auth/presentation/pin_provider.dart';
import 'package:toy_depderi/features/auth/presentation/pin_screen.dart';
import 'package:toy_depderi/features/license/presentation/license_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// App version (e.g. "1.0.0") read from the platform package metadata.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return info.version;
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final license = ref.watch(licenseProvider);
    final entitlement = ref.watch(entitlementProvider);
    final version = ref.watch(appVersionProvider).valueOrNull ?? '';

    // Offer the 30-day trial only when nothing already grants Pro (no active
    // license, no running trial, not grandfathered). The trial is normally
    // auto-requested at first launch; this is the manual entry point for the
    // case where that best-effort request didn't land (offline, etc.).
    final canStartTrial = !entitlement.isPro;

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(
              l10n.settings,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 16),

            // ── Workspace card ──
            _WorkspaceCard(
              currency: settings.displayCurrency,
              language: settings.language.toUpperCase(),
              licenseActive: license.isActive,
              licenseLabel: license.isActive
                  ? l10n.licenseActive
                  : l10n.licenseActivation,
              version: version,
            ),
            const SizedBox(height: 20),

            // ── Profile ──
            _SectionHeader(l10n.profileSection),
            const SizedBox(height: 8),
            _CardGroup(
              children: [_ProfileNameRow(userName: settings.userName)],
            ),
            const SizedBox(height: 20),

            // ── Currency ──
            _SectionHeader(l10n.displayCurrency),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.displayCurrency,
                        style: AppTextStyles.bodyStrong,
                      ),
                      const SizedBox(height: 10),
                      HspSegmented<String>(
                        value: settings.displayCurrency,
                        options: const [('TMT', 'TMT'), ('USD', 'USD')],
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .setDisplayCurrency(v),
                      ),
                    ],
                  ),
                ),
                const _Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.defaultRate,
                              style: AppTextStyles.bodyStrong,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              '1 USD =',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.text3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _RateChip(
                        rate: settings.defaultRate,
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .setDefaultRate(v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Language ──
            _SectionHeader(l10n.language),
            const SizedBox(height: 8),
            _CardGroup(
              padding: const EdgeInsets.all(6),
              children: [
                _LanguageRow(
                  label: l10n.turkmen,
                  flagColors: const [Color(0xFF00B05C), Color(0xFFDA0000)],
                  selected: settings.language == 'tk',
                  onTap: () =>
                      ref.read(settingsProvider.notifier).setLanguage('tk'),
                ),
                _LanguageRow(
                  label: l10n.russian,
                  flagColors: const [
                    Colors.white,
                    Color(0xFF1E50A2),
                    Color(0xFFDA291C)
                  ],
                  selected: settings.language == 'ru',
                  onTap: () =>
                      ref.read(settingsProvider.notifier).setLanguage('ru'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Expenses ──
            _SectionHeader(l10n.expenses),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                _ToggleRow(
                  icon: Icons.receipt_long_rounded,
                  iconVariant: HspIconBoxVariant.negative,
                  label: l10n.expenseTracking,
                  subtitle: l10n.expenseTrackingDesc,
                  value: settings.expensesEnabled,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setExpensesEnabled(v),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Security ──
            _SectionHeader(l10n.pinSection),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                _ToggleRow(
                  icon: Icons.lock_outline_rounded,
                  iconVariant: HspIconBoxVariant.primary,
                  label: l10n.enablePin,
                  subtitle: l10n.pinSubtitle,
                  value: settings.pinEnabled,
                  onChanged: (v) async {
                    if (v) {
                      final didSetPin = await showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const _ChangePinSheet(),
                      );
                      if (didSetPin == true && context.mounted) {
                        await ref
                            .read(settingsProvider.notifier)
                            .setPinEnabled(true);
                        ref.read(pinProvider.notifier).authenticate();
                      }
                      return;
                    }

                    await ref
                        .read(settingsProvider.notifier)
                        .setPinEnabled(false);
                    if (context.mounted) {
                      await ref.read(pinRepositoryProvider).clearPin();
                      ref.read(pinProvider.notifier).authenticate();
                    }
                  },
                ),
                if (settings.pinEnabled) ...[
                  const _Divider(),
                  _NavRow(
                    icon: Icons.edit_outlined,
                    iconVariant: HspIconBoxVariant.primary,
                    label: l10n.changePin,
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const _ChangePinSheet(),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // ── Data ──
            _SectionHeader(l10n.autoApplyCredit),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                _ToggleRow(
                  icon: Icons.auto_fix_high_outlined,
                  iconVariant: HspIconBoxVariant.warning,
                  label: l10n.autoApplyCredit,
                  subtitle: l10n.autoApplyCreditDesc,
                  value: settings.autoApplyCreditBalance,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setAutoApplyCredit(v),
                ),
                const _Divider(),
                _NavRow(
                  icon: Icons.delete_outline_rounded,
                  iconVariant: HspIconBoxVariant.negative,
                  label: l10n.recycleBin,
                  onTap: () => context.push('/app/recycle-bin'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── License ──
            _SectionHeader(l10n.licenseSection),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                if (license.isActive) ...[
                  _InfoTile(
                    icon: Icons.verified_rounded,
                    iconVariant: HspIconBoxVariant.primary,
                    title: l10n.licenseActive,
                    subtitle: license.expiresAt != null
                        ? l10n.licenseExpires(
                            DateFormat.yMd().format(license.expiresAt!))
                        : l10n.licenseNoExpiry,
                  ),
                  if (license.manualEnabled) ...[
                    const _Divider(),
                    _InfoTile(
                      icon: Icons.edit_note_rounded,
                      iconVariant: HspIconBoxVariant.primary,
                      title: l10n.manualEntryEnabled,
                    ),
                  ],
                  if (license.voiceEnabled) ...[
                    const _Divider(),
                    _InfoTile(
                      icon: Icons.mic_outlined,
                      iconVariant: HspIconBoxVariant.primary,
                      title: l10n.voiceEntryEnabled,
                    ),
                  ],
                ] else ...[
                  if (canStartTrial) ...[
                    const _FreeTrialTile(),
                    const _Divider(),
                  ],
                  _NavRow(
                    icon: Icons.verified_user_outlined,
                    iconVariant: HspIconBoxVariant.primary,
                    label: l10n.licenseActivation,
                    onTap: () => context.go('/license'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // ── Backup ──
            _SectionHeader(l10n.backupSection),
            const SizedBox(height: 8),
            const _CardGroup(
              children: [_BackupRestoreSection()],
            ),
            const SizedBox(height: 20),

            // ── Support ──
            _SectionHeader(l10n.supportSection),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                _NavRow(
                  icon: Icons.help_outline_rounded,
                  iconVariant: HspIconBoxVariant.info,
                  label: l10n.helpAndSupport,
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AppDialog(
                      title: l10n.helpAndSupport,
                      content: Text(
                        l10n.licenseSupportContact,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text2,
                        ),
                      ),
                      actions: [
                        DialogPrimaryButton(
                          label: l10n.confirm,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
                _NavRow(
                  icon: Icons.shield_outlined,
                  iconVariant: HspIconBoxVariant.primary,
                  label: l10n.privacyTitle,
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AppDialog(
                      title: l10n.privacyTitle,
                      content: Text(
                        l10n.privacyNote,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text2,
                        ),
                      ),
                      actions: [
                        DialogPrimaryButton(
                          label: l10n.confirm,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
                _NavRow(
                  icon: Icons.menu_book_outlined,
                  iconVariant: HspIconBoxVariant.info,
                  label: l10n.guideNavLabel,
                  onTap: () => context.push('/guide'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── About ──
            _SectionHeader(l10n.about),
            const SizedBox(height: 8),
            _CardGroup(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const HspIconBox(
                        icon: Icons.info_outline_rounded,
                        size: 34,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.version,
                        style: AppTextStyles.bodyStrong,
                      ),
                      const Spacer(),
                      Text(
                        version,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Workspace Card ──────────────────────────────────────────────────────────

class _WorkspaceCard extends StatelessWidget {
  final String currency;
  final String language;
  final bool licenseActive;
  final String licenseLabel;
  final String version;

  const _WorkspaceCard({
    required this.currency,
    required this.language,
    required this.licenseActive,
    required this.licenseLabel,
    required this.version,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkGradientStart, AppColors.darkGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HspAvatar(name: 'MA', size: HspAvatarSize.md, tone: 0),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.workspace,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onDark2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppLocalizations.of(context)!.settings,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.onDarkTint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  version.isEmpty ? '' : 'v$version',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DarkBadge(label: currency),
              _DarkBadge(label: language),
              if (licenseActive)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0x38FFFFFF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check,
                          size: 11, color: AppColors.onDarkPos),
                      const SizedBox(width: 4),
                      Text(
                        licenseLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onDarkPos,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _DarkBadge(label: licenseLabel),
            ],
          ),
        ],
      ),
    );
  }
}

class _DarkBadge extends StatelessWidget {
  final String label;
  const _DarkBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.onDarkTint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ── Building blocks ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.text3,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _CardGroup extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets? padding;
  const _CardGroup({required this.children, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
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

// ── Row types ───────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final HspIconBoxVariant iconVariant;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.iconVariant,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          HspIconBox(icon: icon, variant: iconVariant, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodyStrong,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text3,
                    ),
                  ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final HspIconBoxVariant iconVariant;
  final String label;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.iconVariant,
    required this.label,
    required this.onTap,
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
            HspIconBox(icon: icon, variant: iconVariant, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyStrong,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.text3,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final HspIconBoxVariant iconVariant;
  final String title;
  final String? subtitle;

  const _InfoTile({
    required this.icon,
    required this.iconVariant,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          HspIconBox(icon: icon, variant: iconVariant, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyStrong,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text3,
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

// ── Language row ─────────────────────────────────────────────────────────────

class _LanguageRow extends StatelessWidget {
  final String label;
  final List<Color> flagColors;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageRow({
    required this.label,
    required this.flagColors,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: AppColors.divider, width: 0.5),
                gradient: flagColors.length == 3
                    ? LinearGradient(
                        colors: flagColors,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.33, 0.33, 0.66],
                      )
                    : LinearGradient(
                        colors: [
                          flagColors[0],
                          flagColors[0],
                          flagColors[1],
                          flagColors[1],
                          flagColors[0],
                          flagColors[0],
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: const [0, 0.6, 0.6, 0.7, 0.7, 1.0],
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyStrong,
              ),
            ),
            _RadioDot(selected: selected),
          ],
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;
  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.primary : Colors.transparent,
        border:
            selected ? null : Border.all(color: AppColors.divider, width: 2),
      ),
    );
  }
}

// ── Rate chip ───────────────────────────────────────────────────────────────

class _RateChip extends StatefulWidget {
  final double rate;
  final ValueChanged<double> onChanged;
  const _RateChip({required this.rate, required this.onChanged});

  @override
  State<_RateChip> createState() => _RateChipState();
}

class _RateChipState extends State<_RateChip> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.rate.toString());
  }

  @override
  void didUpdateWidget(_RateChip old) {
    super.didUpdateWidget(old);
    if (old.rate != widget.rate && _ctrl.text != widget.rate.toString()) {
      _ctrl.text = widget.rate.toString();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 60,
            child: TextField(
              controller: _ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (v) {
                final parsed = double.tryParse(v);
                if (parsed != null && parsed > 0) widget.onChanged(parsed);
              },
            ),
          ),
          const SizedBox(width: 4),
          const Text(
            'TMT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.text3,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Change PIN sheet ────────────────────────────────────────────────────────

class _ChangePinSheet extends StatelessWidget {
  const _ChangePinSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      expand: false,
      builder: (_, sc) => const PinScreen(isSetupMode: true),
    );
  }
}

// ── Backup & restore ────────────────────────────────────────────────────────

class _BackupRestoreSection extends ConsumerStatefulWidget {
  const _BackupRestoreSection();

  @override
  ConsumerState<_BackupRestoreSection> createState() =>
      _BackupRestoreSectionState();
}

class _BackupRestoreSectionState extends ConsumerState<_BackupRestoreSection> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() fn) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _doBackup() =>
      _run(() => ref.read(backupServiceProvider).export());

  Future<void> _doImport() => _run(() async {
        final l10n = AppLocalizations.of(context)!;
        final path = await ref.read(backupServiceProvider).pickBackupFile();
        if (path == null) return;
        if (!mounted) return;

        // Parse + validate WITHOUT touching the database, then show the user
        // exactly what will replace their data before committing. Restore is
        // irreversible (ROADMAP §1.3 / §10), so a generic confirm is not enough.
        final BackupPreview preview;
        try {
          preview = await ref.read(backupServiceProvider).previewFromFile(path);
        } on BackupVersionException {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.restoreBackupTooNew)),
            );
          }
          return;
        } on BackupParseException {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.restoreBackupInvalid)),
            );
          }
          return;
        }
        if (!mounted) return;

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => _RestorePreviewDialog(preview: preview, l10n: l10n),
        );
        if (confirmed != true) return;

        await ref.read(backupServiceProvider).importFromFile(path);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.fileRestoreSuccess)));
        }
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_busy) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        _NavRow(
          icon: Icons.upload_outlined,
          iconVariant: HspIconBoxVariant.primary,
          label: l10n.backupNow,
          onTap: _doBackup,
        ),
        const _Divider(),
        _NavRow(
          icon: Icons.download_outlined,
          iconVariant: HspIconBoxVariant.warning,
          label: l10n.restoreFromFile,
          onTap: _doImport,
        ),
      ],
    );
  }
}

// ── Free trial ──────────────────────────────────────────────────────────────

/// Manual entry point for the 30-day Pro trial. The trial is normally requested
/// automatically at first launch (see entitlementBootstrap); this lets the user
/// trigger it from Settings if that best-effort attempt failed (offline, etc.).
class _FreeTrialTile extends ConsumerStatefulWidget {
  const _FreeTrialTile();

  @override
  ConsumerState<_FreeTrialTile> createState() => _FreeTrialTileState();
}

class _FreeTrialTileState extends ConsumerState<_FreeTrialTile> {
  bool _busy = false;

  Future<void> _startTrial() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final runtimeConfig = ref.read(runtimeConfigProvider);
      final appVersion = await ref.read(appVersionProvider.future);
      final trial = await ref.read(trialServiceProvider).requestTrial(
            distributionChannel: runtimeConfig.distributionChannel.name,
            appVersion: appVersion,
          );
      if (!mounted) return;
      if (trial != null) {
        ref.read(trialStateProvider.notifier).state = trial;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.trialActivatedMessage)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.trialActivationFailed)),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.trialActivationFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: _busy ? null : _startTrial,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const HspIconBox(
              icon: Icons.workspace_premium_rounded,
              variant: HspIconBoxVariant.warning,
              size: 34,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.startFreeTrial,
                    style: AppTextStyles.bodyStrong,
                  ),
                  Text(
                    l10n.startFreeTrialDesc,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text3,
                    ),
                  ),
                ],
              ),
            ),
            if (_busy)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.text3,
              ),
          ],
        ),
      ),
    );
  }
}


class _RestorePreviewDialog extends StatelessWidget {
  final BackupPreview preview;
  final AppLocalizations l10n;

  const _RestorePreviewDialog({required this.preview, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final exportedAt = preview.exportedAt;
    return AppDialog(
      title: l10n.restorePreviewTitle,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (exportedAt != null)
              _row(l10n.restoreBackupDate,
                  DateFormat.yMd().add_Hm().format(exportedAt.toLocal())),
            if (preview.appVersion != null)
              _row(l10n.restoreAppVersion, preview.appVersion!),
            _row(l10n.restoreSchemaVersion, 'v${preview.schemaVersion}'),
            const Divider(height: 20),
            _row('Adamlar', '${preview.people}'),
            _row('Dabaralar', '${preview.events}'),
            _row('Myhmanlar', '${preview.guests}'),
            _row('Sowgatlar', '${preview.gifts}'),
            _row('Çykdajylar', '${preview.expenses}'),
            _row('Karzlar', '${preview.loans}'),
            const SizedBox(height: 16),
            Text(
              l10n.restoreReplacesCurrentData,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.negative,
              ),
            ),
          ],
        ),
      ),
      actions: [
        DialogSecondaryButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        DialogPrimaryButton(
          label: l10n.restore,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontSize: 14, color: AppColors.text2)),
            ),
            const SizedBox(width: 12),
            Text(value,
                textAlign: TextAlign.right, style: AppTextStyles.bodyStrong),
          ],
        ),
      );
}

class _ProfileNameRow extends ConsumerWidget {
  final String? userName;
  const _ProfileNameRow({required this.userName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final hasName = userName != null && userName!.isNotEmpty;
    return InkWell(
      onTap: () => _editName(context, ref, l10n),
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const HspIconBox(
              icon: Icons.person_outline_rounded,
              variant: HspIconBoxVariant.primary,
              size: 34,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.profileNameLabel,
                    style: AppTextStyles.bodyStrong,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasName ? userName! : l10n.profileNameUnset,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: hasName ? AppColors.text2 : AppColors.text3,
                    ),
                  ),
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

  Future<void> _editName(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final controller = TextEditingController(text: userName ?? '');
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AppDialog(
        title: l10n.profileNameLabel,
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.profileNameHint,
          ),
          onSubmitted: (_) {
            ref.read(settingsProvider.notifier).setUserName(controller.text);
            Navigator.of(dialogContext).pop();
          },
        ),
        actions: [
          DialogSecondaryButton(
            label: l10n.cancel,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          DialogPrimaryButton(
            label: l10n.save,
            onPressed: () {
              ref.read(settingsProvider.notifier).setUserName(controller.text);
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      ),
    );
  }
}

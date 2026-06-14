import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/add_sheet.dart';
import 'package:toy_depderi/core/widgets/amount_display_widget.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';
import 'package:toy_depderi/features/onboarding/presentation/first_run_welcome_provider.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';
import 'package:toy_depderi/features/dashboard/presentation/share_export_sheet.dart';
import 'package:toy_depderi/features/inbox/presentation/text_note_sheet.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_providers.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final totalReceivable = ref.watch(totalReceivableProvider).valueOrNull ?? 0;
    final totalPayable = ref.watch(totalPayableProvider).valueOrNull ?? 0;
    final expensesThisMonth =
        ref.watch(expensesThisMonthProvider).valueOrNull ?? 0;
    final overdueCount = ref.watch(overdueCountProvider);
    final favorites = ref.watch(favoriteContactsProvider);
    final contactBalances = ref.watch(contactBalanceItemsProvider);

    final entitlement = ref.watch(entitlementProvider);
    final int? trialDaysLeft = (entitlement.plan == Plan.proTrial &&
            entitlement.expiresAt != null &&
            !entitlement.isExpired)
        ? (entitlement.expiresAt!.difference(DateTime.now()).inHours / 24)
            .ceil()
        : null;

    // Proactive renewal nudge for a paid Pro license nearing expiry
    // (ROADMAP §13 #6 — distinct from the trial banner above). Only within the
    // last two weeks so it nudges without nagging all year.
    final int? proExpiryDaysLeft = (entitlement.plan == Plan.pro &&
            entitlement.expiresAt != null &&
            !entitlement.isExpired)
        ? (entitlement.expiresAt!.difference(DateTime.now()).inHours / 24)
            .ceil()
        : null;
    final bool proExpiringSoon =
        proExpiryDaysLeft != null && proExpiryDaysLeft <= 14;

    final sections = <Widget>[
      const _FirstRunWelcomeGate(),
      const _DashboardHeader(),
      _HeroBalanceCard(
        netLabel: l.netBalance,
        receivableLabel: l.totalReceivable,
        payableLabel: l.totalPayable,
        receivable: totalReceivable,
        payable: totalPayable,
        currency: settings.displayCurrency,
        kassaBalance: ref.watch(kassaTodayBalanceProvider),
        kassaLabel: l.kassaBalance,
      ),
      if (trialDaysLeft != null)
        _NoticeCard(
          icon: Icons.workspace_premium_rounded,
          text: trialDaysLeft <= 0
              ? l.trialEndsToday
              : l.trialDaysLeft(trialDaysLeft),
          onTap: () => context.push('/license'),
        ),
      if (proExpiringSoon)
        _NoticeCard(
          icon: Icons.workspace_premium_rounded,
          text: l.licenseExpiresSoon(proExpiryDaysLeft),
          onTap: () => context.push('/license'),
        ),
      if (settings.expensesEnabled)
        _StatBox(
          label: l.expensesThisMonth,
          amount: expensesThisMonth,
          currency: settings.displayCurrency,
          dotColor: AppColors.negativeOn,
          onTap: () => context.push('/app/expenses'),
          onSurface: true,
        ),
      _StatBox(
        label: l.kassaBalance,
        amount: ref.watch(kassaTodayBalanceProvider),
        currency: 'TMT',
        dotColor: AppColors.primary,
        onTap: () => context.push('/app/kassa'),
        onSurface: true,
      ),
      if (overdueCount > 0)
        _NoticeCard(
          icon: Icons.warning_amber_rounded,
          text: l.overdueCount(overdueCount),
          onTap: () => context.push('/app/transactions'),
        ),
      Consumer(
        builder: (context, ref, _) {
          final count = ref.watch(pendingCaptureCountProvider).valueOrNull ?? 0;
          if (count == 0) return const SizedBox.shrink();
          return _NoticeCard(
            icon: Icons.inbox,
            text: l.inboxDashboardNudge(count),
            onTap: () => context.push('/app/inbox'),
          );
        },
      ),
      _SectionTitle(title: l.quickActions),
      const SizedBox(height: 10),
      _PrimaryActionTile(
        label: l.addSheetOpen,
        icon: Icons.add_rounded,
        onTap: () => showAddSheet(context, ref),
      ),
      const SizedBox(height: 8),
      const _QuickNoteCard(),
      if (favorites.isNotEmpty) _FavoritesSection(favorites: favorites),
      _SectionTitle(title: l.contacts),
      if (contactBalances.isEmpty)
        _EmptyCard(
          message: l.emptyContacts,
          actionLabel: l.addContact,
          onAction: () => context.push('/app/contacts/add'),
        )
      else
        _ContactBalanceSection(
          items: contactBalances,
          displayCurrency: settings.displayCurrency,
        ),
      const SizedBox(height: 96),
    ];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(totalReceivableProvider);
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            itemCount: sections.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) => sections[index],
          ),
        ),
      ),
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────

/// Builds the dashboard greeting line. When [name] is non-empty, appends it
/// after the time-based [greeting] (e.g. "Ertiriňiz haýyrly, Aman").
String composeGreeting(String greeting, String? name) {
  final trimmed = name?.trim();
  if (trimmed == null || trimmed.isEmpty) return greeting;
  return '$greeting, $trimmed';
}

class _DashboardHeader extends ConsumerWidget {
  const _DashboardHeader();

  String _greeting(AppLocalizations l) {
    final h = DateTime.now().hour;
    if (h < 6) return l.greetingNight;
    if (h < 12) return l.greetingMorning;
    if (h < 18) return l.greetingDay;
    return l.greetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final userName = ref.watch(settingsProvider).userName;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                composeGreeting(_greeting(l), userName),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text2,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Toý depderi',
                style: AppTextStyles.title,
              ),
            ],
          ),
        ),
        const _ShareButton(),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.5),
          ),
          child: IconButton(
            onPressed: () => context.push('/app/reports'),
            tooltip: l.reports,
            icon: const Icon(
              Icons.insert_chart_outlined_rounded,
              color: AppColors.text,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.5),
          ),
          child: IconButton(
            onPressed: () => context.go('/app/settings'),
            icon: const Icon(Icons.settings_rounded, color: AppColors.text),
            tooltip: l.navSettings,
          ),
        ),
      ],
    );
  }
}

/// Share button in the dashboard header — opens the export/share sheet.
class _ShareButton extends ConsumerWidget {
  const _ShareButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 0.5),
      ),
      child: IconButton(
        onPressed: () => showShareExportSheet(context, ref),
        tooltip: l.shareExport,
        icon: const Icon(
          Icons.ios_share_rounded,
          color: AppColors.text,
        ),
      ),
    );
  }
}

// ── Hero balance card ───────────────────────────────────────────────────────

class _HeroBalanceCard extends StatelessWidget {
  final String netLabel;
  final String receivableLabel;
  final String payableLabel;
  final int receivable;
  final int payable;
  final String currency;

  /// When non-null, the hero shows the kassa balance instead of net balance
  /// (kassa-first dashboard for Pro users with the kassa module enabled).
  final int? kassaBalance;
  final String? kassaLabel;

  const _HeroBalanceCard({
    required this.netLabel,
    required this.receivableLabel,
    required this.payableLabel,
    required this.receivable,
    required this.payable,
    required this.currency,
    this.kassaBalance,
    this.kassaLabel,
  });

  @override
  Widget build(BuildContext context) {
    final net = receivable - payable;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkGradientStart, AppColors.darkGradientEnd],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.onDarkTint,
                  width: 1.5,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kassaBalance != null ? kassaLabel! : netLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onDark2,
                  ),
                ),
                const SizedBox(height: 8),
                AmountDisplayWidget(
                  amount: kassaBalance ?? net,
                  currency: kassaBalance != null ? 'TMT' : currency,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onDark,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _StatBox(
                        label: receivableLabel,
                        amount: receivable,
                        currency: currency,
                        dotColor: AppColors.onDarkPos,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatBox(
                        label: payableLabel,
                        amount: payable,
                        currency: currency,
                        dotColor: AppColors.onDarkNeg,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final int amount;
  final String currency;
  final Color dotColor;
  final VoidCallback? onTap;
  final bool onSurface;

  const _StatBox({
    required this.label,
    required this.amount,
    required this.currency,
    required this.dotColor,
    this.onTap,
    this.onSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = onSurface ? AppColors.text2 : AppColors.onDark2;
    final amountColor = onSurface ? AppColors.text : AppColors.onDark;

    final content = Container(
      decoration: BoxDecoration(
        color: onSurface ? AppColors.surface : AppColors.onDarkTint,
        borderRadius: BorderRadius.circular(16),
        border:
            onSurface ? Border.all(color: AppColors.divider, width: 0.5) : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AmountDisplayWidget(
            amount: amount,
            currency: currency,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: amountColor,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;

    final tappableContent = onSurface
        ? Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider, width: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.text2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AmountDisplayWidget(
                        amount: amount,
                        currency: currency,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.text3,
                  size: 20,
                ),
              ],
            ),
          )
        : content;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: tappableContent,
      ),
    );
  }
}

// ── Notice card ─────────────────────────────────────────────────────────────

class _NoticeCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _NoticeCard({required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warningSoft,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              HspIconBox(
                icon: icon,
                variant: HspIconBoxVariant.warning,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warningOn,
                  ),
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.warningOn),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quick actions ───────────────────────────────────────────────────────────

/// Prominent, full-width primary action button (the main "add transaction").
class _PrimaryActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const _PrimaryActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Voice/text capture shortcuts. The caption teaches the loop: these create
/// notes on the Bellikler page, which are converted into transactions later.
class _QuickNoteCard extends ConsumerWidget {
  const _QuickNoteCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final canNotes = ref.watch(canUseNotesProvider);
    void upsell() =>
        showUpgradeSheet(context, ref, reason: l.upgradeProFeature);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: _NoteShortcut(
              icon: Icons.mic_rounded,
              label: l.voiceNoteTile,
              onTap: canNotes ? () => context.push('/app/capture') : upsell,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _NoteShortcut(
              icon: Icons.edit_note_rounded,
              label: l.textNoteTile,
              onTap: canNotes ? () => showTextNoteSheet(context, ref) : upsell,
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.arrow_forward_rounded,
              size: 13, color: AppColors.text3),
          const SizedBox(width: 4),
          Text(l.quickNoteCardCaption,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text3)),
        ]),
      ]),
    );
  }
}

class _NoteShortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NoteShortcut(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Icon(icon, size: 18, color: AppColors.primaryDeep),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDeep)),
        ]),
      ),
    );
  }
}

// ── Favorites ───────────────────────────────────────────────────────────────

class _FavoritesSection extends StatelessWidget {
  final List<Contact> favorites;

  const _FavoritesSection({required this.favorites});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: l.favoriteContacts),
        const SizedBox(height: 10),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, index) {
              final c = favorites[index];
              return PressableScale(
                onTap: () => context.push('/app/contacts/${c.id}'),
                child: SizedBox(
                  width: 60,
                  child: Column(
                    children: [
                      HspAvatar(
                        name: c.name,
                        size: HspAvatarSize.lg,
                        tone: c.id.hashCode,
                        badge: true,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.name.split(' ').first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Section title ───────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.sectionTitle,
    );
  }
}

// ── Contact balance list ────────────────────────────────────────────────────

class _ContactBalanceSection extends StatelessWidget {
  final List<ContactBalanceItem> items;
  final String displayCurrency;

  const _ContactBalanceSection({
    required this.items,
    required this.displayCurrency,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, index) => _ContactBalanceTile(
        item: items[index],
        displayCurrency: displayCurrency,
      ),
    );
  }
}

class _ContactBalanceTile extends StatelessWidget {
  final ContactBalanceItem item;
  final String displayCurrency;

  const _ContactBalanceTile({
    required this.item,
    required this.displayCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.push('/app/contacts/${item.contact.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              HspAvatar(
                name: item.contact.name,
                size: HspAvatarSize.md,
                tone: item.contact.id.hashCode,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.contact.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (item.receivable > 0)
                          _BalancePill(
                            label: l.receivable,
                            amount: item.receivable,
                            currency: displayCurrency,
                            background: AppColors.primarySoft,
                            foreground: AppColors.primary,
                          ),
                        if (item.payable > 0)
                          _BalancePill(
                            label: l.payable,
                            amount: item.payable,
                            currency: displayCurrency,
                            background: AppColors.negativeSoft,
                            foreground: AppColors.negativeOn,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.text3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalancePill extends StatelessWidget {
  final String label;
  final int amount;
  final String currency;
  final Color background;
  final Color foreground;

  const _BalancePill({
    required this.label,
    required this.amount,
    required this.currency,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
          AmountDisplayWidget(
            amount: amount,
            currency: currency,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ─────────────────────────────────────────────────────────────

class _EmptyCard extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyCard({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(
              color: AppColors.text3,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Invisible widget that shows the one-time welcome popup once the first-run
/// flag has loaded as `false`. Renders nothing.
class _FirstRunWelcomeGate extends ConsumerStatefulWidget {
  const _FirstRunWelcomeGate();

  @override
  ConsumerState<_FirstRunWelcomeGate> createState() =>
      _FirstRunWelcomeGateState();
}

class _FirstRunWelcomeGateState extends ConsumerState<_FirstRunWelcomeGate> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    final seen = ref.watch(firstRunWelcomeProvider);
    // null = loading, true = already seen, false = show once.
    if (!_handled && seen == false) {
      _handled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showWelcome(context);
      });
    }
    return const SizedBox.shrink();
  }

  Future<void> _showWelcome(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final notifier = ref.read(firstRunWelcomeProvider.notifier);
    final settings = ref.read(settingsProvider.notifier);

    void saveName() {
      if (controller.text.trim().isNotEmpty) {
        settings.setUserName(controller.text);
      }
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AppDialog(
        title: l.welcomeTitle,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.welcomeNameLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text2,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              autofocus: false,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(hintText: l.welcomeNameHint),
            ),
            const SizedBox(height: 16),
            Text(
              l.welcomeGuideLine,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: AppColors.text3,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                saveName();
                notifier.markSeen();
                Navigator.of(dialogContext).pop();
                context.push('/guide');
              },
              child: Text(
                l.welcomeOpenGuide,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          DialogSecondaryButton(
            label: l.welcomeSkip,
            onPressed: () {
              notifier.markSeen();
              Navigator.of(dialogContext).pop();
            },
          ),
          DialogPrimaryButton(
            label: l.save,
            onPressed: () {
              saveName();
              notifier.markSeen();
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      ),
    );
  }
}

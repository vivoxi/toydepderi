import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

/// Presentational widgets for the add/edit entry screen. They hold no screen
/// state — everything comes in through constructor parameters — so they live
/// apart from the screen's controller logic.

/// Receivable / payable selector card.
class EntryTypeCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final Color bgColor;
  final Color iconBgColor;
  final VoidCallback? onTap;

  const EntryTypeCard({
    super.key,
    required this.selected,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.bgColor,
    required this.iconBgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? bgColor : AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? accentColor : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: selected ? iconBgColor : AppColors.surfaceSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.text2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: selected ? accentColor : AppColors.text,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.text3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A labelled, optionally-tappable detail row (contact, date, …).
class EntryFieldRow extends StatelessWidget {
  final String label;
  final Widget? leading;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  const EntryFieldRow({
    super.key,
    required this.label,
    this.leading,
    required this.value,
    this.valueColor,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppColors.text3,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppColors.text,
                    ),
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  const Icon(Icons.chevron_right_rounded,
                      size: 16, color: AppColors.text3),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Locked settlement display used for `dueCash` entries (which can't switch
/// settlement mode inline).
class EntryReadOnlySettlementPill extends StatelessWidget {
  final String label;

  const EntryReadOnlySettlementPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded,
              size: 16, color: AppColors.text3),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.text2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A one-line "Kassa +X / −X" note shown when an entry is marked paid on the
/// spot, so the user sees that a cash sale/purchase moves the drawer.
class EntryKassaEffectHint extends StatelessWidget {
  final String text;
  final bool negative;

  const EntryKassaEffectHint(
      {super.key, required this.text, required this.negative});

  @override
  Widget build(BuildContext context) {
    final bg = negative ? AppColors.negativeSoft : AppColors.primarySoft;
    final fg = negative ? AppColors.negativeDeep : AppColors.primaryDeep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(negative ? Icons.north_rounded : Icons.south_rounded,
              size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

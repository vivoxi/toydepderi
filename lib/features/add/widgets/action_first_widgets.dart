import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';
import 'package:toy_depderi/features/add/action_first_logic.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';

/// Presentational building blocks for the action-first add sheet. They are
/// stateless and prop-driven, so they live apart from the sheet's step/save
/// controller logic.

/// One selectable operation on the operation step: the (action, intent) pair it
/// records plus the icon/label/colour shown for it.
class OperationChoice {
  final LedgerActionKind action;
  final IntentKind intent;
  final IconData icon;
  final String label;
  final Color color;

  const OperationChoice({
    required this.action,
    required this.intent,
    required this.icon,
    required this.label,
    required this.color,
  });
}

/// Two-column responsive grid used for the audience and operation tiles.
class ActionTileGrid extends StatelessWidget {
  final List<Widget> children;
  const ActionTileGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// A tappable tile (icon + label, optional subtitle) for audience/operation
/// choices.
class ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;

  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: subtitle == null ? 92 : 126,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const Spacer(),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            if (subtitle case final subtitle?) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The live "what this records" preview shown above the save button.
class ActionPreviewBox extends StatelessWidget {
  final String text;
  const ActionPreviewBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: AppColors.text2,
        ),
      ),
    );
  }
}

/// Favourite-contact avatar shown in the person step's horizontal strip.
class ActionContactAvatar extends StatelessWidget {
  final Contact contact;
  final VoidCallback onTap;

  const ActionContactAvatar({
    super.key,
    required this.contact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            HspAvatar(
              name: contact.name,
              size: HspAvatarSize.md,
              tone: contact.id.hashCode,
            ),
            const SizedBox(height: 4),
            Text(
              contact.name.split(' ').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.text2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick voice/text-note row offered on the audience step.
class ActionNoteRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const ActionNoteRow({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      tileColor: AppColors.warningSoft,
      leading: Icon(icon, color: AppColors.warningOn),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.warningOn,
        ),
      ),
      onTap: onTap,
    );
  }
}

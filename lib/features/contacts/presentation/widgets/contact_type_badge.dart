import 'package:flutter/material.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';

class ContactTypeBadge extends StatelessWidget {
  final ContactType type;
  const ContactTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, bg, fg) = switch (type) {
      ContactType.customer => (
          l10n.customer,
          AppColors.primarySoft,
          AppColors.primary,
        ),
      ContactType.supplier => (
          l10n.supplier,
          AppColors.warningSoft,
          AppColors.warningOn,
        ),
      ContactType.both => (
          l10n.both,
          AppColors.infoSoft,
          AppColors.infoOn,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

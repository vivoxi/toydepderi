import 'package:flutter/material.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

enum HspStatus { open, partial, closed, overdue }

class HspStatusChip extends StatelessWidget {
  final HspStatus status;

  const HspStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, bg, fg) = switch (status) {
      HspStatus.open => (l10n.statusOpen, AppColors.warningSoft, AppColors.warningOn),
      HspStatus.partial =>
        (l10n.statusPartial, AppColors.infoSoft, AppColors.infoOn),
      HspStatus.closed =>
        (l10n.statusClosed, AppColors.primarySoft, AppColors.primary),
      HspStatus.overdue =>
        (l10n.overdue, AppColors.negativeSoft, AppColors.negativeOn),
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

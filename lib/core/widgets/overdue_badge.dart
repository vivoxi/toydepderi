import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/localization/l10n.dart';

class OverdueBadge extends StatelessWidget {
  const OverdueBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.negativeSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        AppLocalizations.of(context)!.overdue,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.negativeOn,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

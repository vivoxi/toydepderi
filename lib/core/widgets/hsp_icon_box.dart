import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

enum HspIconBoxVariant { primary, negative, warning, info, dark }

class HspIconBox extends StatelessWidget {
  final IconData icon;
  final HspIconBoxVariant variant;
  final double size;

  const HspIconBox({
    super.key,
    required this.icon,
    this.variant = HspIconBoxVariant.primary,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      HspIconBoxVariant.primary => (AppColors.primarySoft, AppColors.primary),
      HspIconBoxVariant.negative => (AppColors.negativeSoft, AppColors.negativeOn),
      HspIconBoxVariant.warning => (AppColors.warningSoft, AppColors.warningOn),
      HspIconBoxVariant.info => (AppColors.infoSoft, AppColors.infoOn),
      HspIconBoxVariant.dark => (AppColors.onDarkTint, AppColors.onDark),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

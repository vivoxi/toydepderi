import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

/// Canonical text scale for the app. The design system asks for centralized
/// styles rather than hand-written `TextStyle(...)` on every screen — use these
/// tokens so a future scale change is one edit, and so the legibility floor
/// (nothing below 12, body at 14) is enforced in one place.
///
/// Tokens bake in the most common colour; override per-use with `.copyWith`
/// (e.g. `AppTextStyles.caption.copyWith(color: AppColors.primary)`).
class AppTextStyles {
  AppTextStyles._();

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Large amount headline (hero balance card). Tabular figures so digits align.
  static const amountHero = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
    fontFeatures: _tabular,
  );

  /// Screen / large card title.
  static const title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  /// Section heading inside a screen.
  static const sectionTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
  );

  /// Default body text.
  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );

  /// Emphasised body (names, primary row text).
  static const bodyStrong = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  /// Secondary label (stat-box labels, field labels). Floor-respecting 12.5.
  static const label = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppColors.text2,
  );

  /// Caption / timestamp / helper text. The legibility floor: 12.
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.text2,
  );

  /// Letter-spaced overline used for date-group headers and the like.
  static const overline = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AppColors.text3,
  );
}

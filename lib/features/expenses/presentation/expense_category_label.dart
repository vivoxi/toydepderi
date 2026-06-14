import 'package:toy_depderi/core/localization/app_localizations.dart';
import '../domain/expense_category.dart';

/// Maps a display name (preset key or custom name) to a localized label.
///
/// For preset keys like 'rent', maps to the localized ARB label.
/// For custom names, returns the name as-is.
/// Returns empty string if input is null/empty.
String localizeDisplayName(String? displayName, AppLocalizations l) {
  if (displayName == null || displayName.isEmpty) {
    return '';
  }

  final presetLabels = {
    'rent': l.expenseCategoryRent,
    'transport': l.expenseCategoryTransport,
    'utilities': l.expenseCategoryUtilities,
    'wages': l.expenseCategoryWages,
    'goods': l.expenseCategoryGoods,
    'food': l.expenseCategoryFood,
    'communication': l.expenseCategoryCommunication,
    'other': l.expenseCategoryOther,
  };

  return presetLabels[displayName] ?? displayName;
}

/// Resolves a category to its localized display label.
///
/// For preset categories, maps the presetKey to a localized ARB label.
/// For custom categories, returns the customName.
/// Returns empty string if neither is available.
String expenseCategoryLabel(ExpenseCategory category, AppLocalizations l) {
  return localizeDisplayName(category.getDisplayName(), l);
}

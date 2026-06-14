import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense_category.freezed.dart';

@freezed
class ExpenseCategory with _$ExpenseCategory {
  const factory ExpenseCategory({
    required String id,
    String? presetKey,
    String? customName,
    String? iconKey,
    required int sortOrder,
    @Default(false) bool isArchived,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime localUpdatedAt,
  }) = _ExpenseCategory;

  const ExpenseCategory._();

  /// Returns the display name for this category.
  /// For preset categories, returns the presetKey (for localization by caller).
  /// For custom categories, returns the customName.
  String getDisplayName() {
    if (presetKey != null) {
      return presetKey!;
    }
    return customName ?? '';
  }
}

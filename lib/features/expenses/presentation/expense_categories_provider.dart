import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';

/// Watch all non-archived expense categories (presets + custom).
final allExpenseCategoriesProvider =
    StreamProvider.autoDispose<List<ExpenseCategory>>((ref) async* {
  final dao = ref.watch(expenseCategoriesDaoProvider);
  await dao.ensureDefaultCategories();
  yield* dao.watchAll();
});

/// Provider for creating a new custom expense category.
final createCustomCategoryProvider = FutureProvider.autoDispose
    .family<ExpenseCategory, String>((ref, customName) async {
  final now = DateTime.now();
  final newCategory = ExpenseCategory(
    id: const Uuid().v4(),
    presetKey: null,
    customName: customName,
    iconKey: null,
    sortOrder: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    isArchived: false,
    createdAt: now,
    updatedAt: now,
    localUpdatedAt: now,
  );

  await ref.watch(expenseCategoriesDaoProvider).upsert(newCategory);
  return newCategory;
});

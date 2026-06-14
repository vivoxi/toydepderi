/// Canonical preset expense-category keys and their deterministic row ids.
///
/// The default categories seeded by `ExpenseCategoriesDaoImpl._defaultPresets`
/// use stable ids of the form `cat-<key>` (e.g. `cat-food`). The voice / smart
/// add parser returns a free `category_key` guess from the AI; we normalise it
/// against this set so a parsed expense always lands on a real preset category
/// (falling back to `other` when the guess is missing or unrecognised).
library;

/// The preset category keys, matching `ExpenseCategoriesDaoImpl`.
///
/// `wages` and `goods` are intentionally absent: owing wages or buying goods on
/// credit is a payable (bergi) tracked as a ledger entry, not a
/// counterparty-less expense. An AI guess of either normalises to `other`.
const Set<String> kExpensePresetKeys = {
  'rent',
  'transport',
  'utilities',
  'food',
  'communication',
  'other',
};

/// The preset key used when the AI guess is missing or unrecognised.
const String kDefaultExpensePresetKey = 'other';

/// Normalises an AI-provided category guess to a known preset key.
///
/// Returns [kDefaultExpensePresetKey] when [key] is null or not one of
/// [kExpensePresetKeys].
String normaliseExpensePresetKey(String? key) {
  final trimmed = key?.trim().toLowerCase();
  if (trimmed != null && kExpensePresetKeys.contains(trimmed)) {
    return trimmed;
  }
  return kDefaultExpensePresetKey;
}

/// Maps an AI-provided category guess to a deterministic preset row id
/// (`cat-<key>`), always resolving to a real seeded category.
String expensePresetCategoryId(String? key) =>
    'cat-${normaliseExpensePresetKey(key)}';

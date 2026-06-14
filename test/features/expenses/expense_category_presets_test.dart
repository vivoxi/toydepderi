import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category_presets.dart';

void main() {
  group('normaliseExpensePresetKey', () {
    test('keeps a known key', () {
      expect(normaliseExpensePresetKey('transport'), 'transport');
    });

    test('lowercases and trims', () {
      expect(normaliseExpensePresetKey('  FOOD '), 'food');
    });

    test('falls back to other for unknown key', () {
      expect(normaliseExpensePresetKey('groceries'), 'other');
    });

    test('falls back to other for null', () {
      expect(normaliseExpensePresetKey(null), 'other');
    });

    test('redirects removed goods category to other', () {
      // Buying goods on credit is a payable (ledger entry), not an expense.
      expect(normaliseExpensePresetKey('goods'), 'other');
    });

    test('redirects removed wages category to other', () {
      // Owing wages is a payable (ledger entry), not an expense.
      expect(normaliseExpensePresetKey('wages'), 'other');
    });
  });

  group('expensePresetCategoryId', () {
    test('maps a known key to its seeded preset id', () {
      expect(expensePresetCategoryId('rent'), 'cat-rent');
    });

    test('maps an unknown key to cat-other', () {
      expect(expensePresetCategoryId('xyz'), 'cat-other');
    });
  });
}

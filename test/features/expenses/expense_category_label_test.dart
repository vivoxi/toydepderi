import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';

// Mock AppLocalizations for testing
// ignore: annotate_overrides
class MockAppLocalizations implements AppLocalizations {
  @override
  String get expenseCategoryRent => 'Orun';

  @override
  String get expenseCategoryTransport => 'Ulagym';

  @override
  String get expenseCategoryUtilities => 'Köpeller';

  @override
  String get expenseCategoryWages => 'Salar';

  @override
  String get expenseCategoryGoods => 'Harytlar';

  @override
  String get expenseCategoryFood => 'Iýmit';

  @override
  String get expenseCategoryCommunication => 'Arasnoşyk';

  @override
  String get expenseCategoryOther => 'Ş.a.';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('expenseCategoryLabel', () {
    final l = MockAppLocalizations();

    test('maps preset category (rent) to localized label', () {
      final category = ExpenseCategory(
        id: 'cat-rent',
        presetKey: 'rent',
        sortOrder: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        localUpdatedAt: DateTime.now(),
      );

      final label = expenseCategoryLabel(category, l);
      expect(label, equals('Orun'));
    });

    test('maps preset category (transport) to localized label', () {
      final category = ExpenseCategory(
        id: 'cat-transport',
        presetKey: 'transport',
        sortOrder: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        localUpdatedAt: DateTime.now(),
      );

      final label = expenseCategoryLabel(category, l);
      expect(label, equals('Ulagym'));
    });

    test('returns customName for custom category', () {
      final category = ExpenseCategory(
        id: 'cat-custom-uuid',
        customName: 'Kofe',
        sortOrder: 99,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        localUpdatedAt: DateTime.now(),
      );

      final label = expenseCategoryLabel(category, l);
      expect(label, equals('Kofe'));
    });

    test('returns empty string for category with no preset or custom name', () {
      final category = ExpenseCategory(
        id: 'cat-empty',
        sortOrder: 100,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        localUpdatedAt: DateTime.now(),
      );

      final label = expenseCategoryLabel(category, l);
      expect(label, equals(''));
    });
  });

  group('localizeDisplayName', () {
    final l = MockAppLocalizations();

    test('maps preset key to localized label', () {
      final label = localizeDisplayName('rent', l);
      expect(label, equals('Orun'));
    });

    test('returns custom name as-is', () {
      final label = localizeDisplayName('Kofe', l);
      expect(label, equals('Kofe'));
    });

    test('returns unknown preset key as-is (fallback)', () {
      final label = localizeDisplayName('unknown', l);
      expect(label, equals('unknown'));
    });

    test('returns empty string for null input', () {
      final label = localizeDisplayName(null, l);
      expect(label, equals(''));
    });

    test('returns empty string for empty input', () {
      final label = localizeDisplayName('', l);
      expect(label, equals(''));
    });
  });
}

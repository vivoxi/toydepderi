import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/budget/data/budget_dao.dart';

void main() {
  late AppDatabase db;
  late BudgetDao budget;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    budget = BudgetDao(db);
  });
  tearDown(() async => db.close());

  test('seed creates default categories for the active toý', () async {
    final cats = await budget.watchCategories('toy-default').first;
    expect(cats, isNotEmpty);
    expect(cats.every((c) => c.spent == 0), isTrue);
  });

  test('expenses accumulate as spend on their category', () async {
    final id = await budget.addCategory(
        toyId: 'toy-default', name: 'Test maddasy', sortOrder: 1);
    await budget.setPlanned(id, 1000000);

    await budget.addExpense(
        categoryId: id, amount: 250000, date: DateTime(2026, 10, 1));
    await budget.addExpense(
        categoryId: id, amount: 150000, date: DateTime(2026, 10, 2));

    final cats = await budget.watchCategories('toy-default').first;
    final cat = cats.firstWhere((c) => c.category.id == id);
    expect(cat.category.plannedAmount, 1000000);
    expect(cat.spent, 400000);
  });

  test('setPlanned updates the planned amount', () async {
    final id =
        await budget.addCategory(toyId: 'toy-default', name: 'Plan testi');
    await budget.setPlanned(id, 777000);

    final cats = await budget.watchCategories('toy-default').first;
    final cat = cats.firstWhere((c) => c.category.id == id);
    expect(cat.category.plannedAmount, 777000);
  });
}

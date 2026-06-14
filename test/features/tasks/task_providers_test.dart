import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/tasks/presentation/task_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    addTearDown(container.dispose);
  });

  group('taskCountsProvider', () {
    test('returns zero counts for an empty checklist', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');

      final taskRows = await container.read(tasksProvider.future);
      expect(taskRows, isEmpty);
      expect(container.read(taskCountsProvider), (
        done: taskRows.where((task) => task.isDone).length,
        total: taskRows.length,
      ));
    });

    test('counts completed and total tasks', () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');

      final tasks = container.read(taskDaoProvider);
      final completedTaskId = await tasks.addTask(
        toyId: toy!.id,
        title: 'Book venue',
      );
      await tasks.addTask(toyId: toy.id, title: 'Choose menu');
      await tasks.addTask(toyId: toy.id, title: 'Send invitations');
      await tasks.setDone(completedTaskId, true);

      final taskRows = await container.read(tasksProvider.future);
      final expectedCounts = (
        done: taskRows.where((task) => task.isDone).length,
        total: taskRows.length,
      );
      expect(expectedCounts, (done: 1, total: 3));
      expect(container.read(taskCountsProvider), expectedCounts);
    });
  });

  group('tasksProvider', () {
    test("exposes only the active toý's tasks", () async {
      final toy = await container.read(activeToyProvider.future);
      expect(toy?.id, 'toy-default');

      final now = DateTime.now();
      await db
          .into(db.toys)
          .insert(
            ToyRow(
              id: 'toy-other',
              householdId: toy!.householdId,
              title: 'Other toý',
              brideName: null,
              groomName: null,
              startDate: null,
              endDate: null,
              isActive: false,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final tasks = container.read(taskDaoProvider);
      final activeTaskId = await tasks.addTask(
        toyId: toy.id,
        title: 'Active toý task',
      );
      final otherTaskId = await tasks.addTask(
        toyId: 'toy-other',
        title: 'Other toý task',
      );

      final taskRows = await container.read(tasksProvider.future);
      final visibleTaskIds = taskRows.map((task) => task.id).toSet();

      expect(visibleTaskIds, {activeTaskId});
      expect(visibleTaskIds, isNot(contains(otherTaskId)));
    });
  });
}

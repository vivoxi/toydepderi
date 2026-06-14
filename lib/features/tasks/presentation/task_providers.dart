import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/tasks/data/task_dao.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

final taskDaoProvider = Provider<TaskDao>((ref) {
  return TaskDao(ref.watch(appDatabaseProvider));
});

/// The active toý's checklist.
final tasksProvider = StreamProvider<List<TaskRow>>((ref) {
  final toy = ref.watch(activeToyProvider).valueOrNull;
  if (toy == null) return Stream.value(const []);
  return ref.watch(taskDaoProvider).watchTasks(toy.id);
});

/// (done, total) counts for the checklist progress label.
final taskCountsProvider = Provider<({int done, int total})>((ref) {
  final tasks = ref.watch(tasksProvider).valueOrNull ?? const [];
  final done = tasks.where((t) => t.isDone).length;
  return (done: done, total: tasks.length);
});

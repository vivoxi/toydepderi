import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Reads/writes the wedding to-do checklist (Işler) for a toý. Tasks are a flat
/// list per toý; open items sort before done ones.
class TaskDao {
  final AppDatabase _db;
  TaskDao(this._db);

  Stream<List<TaskRow>> watchTasks(String toyId) {
    return (_db.select(_db.tasks)
          ..where((t) => t.toyId.equals(toyId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.isDone),
            (t) => OrderingTerm(expression: t.sortOrder),
            (t) => OrderingTerm(expression: t.createdAt),
          ]))
        .watch();
  }

  Future<String> addTask({
    required String toyId,
    required String title,
    DateTime? dueDate,
    String? assignee,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.tasks).insert(TasksCompanion.insert(
          id: id,
          toyId: toyId,
          title: title,
          createdAt: now,
          updatedAt: now,
          dueDate: Value(dueDate),
          assignee: Value(assignee),
        ));
    return id;
  }

  Future<void> setDone(String taskId, bool isDone) async {
    await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(isDone: Value(isDone), updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> deleteTask(String taskId) async {
    await (_db.delete(_db.tasks)..where((t) => t.id.equals(taskId))).go();
  }
}

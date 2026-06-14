import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/tasks/data/task_dao.dart';

void main() {
  late AppDatabase db;
  late TaskDao tasks;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tasks = TaskDao(db);
  });
  tearDown(() async => db.close());

  test('a new toý starts with an empty checklist', () async {
    expect(await tasks.watchTasks('toy-default').first, isEmpty);
  });

  test('added tasks appear and round-trip their title', () async {
    await tasks.addTask(toyId: 'toy-default', title: 'Toý mekanyny saýla');
    final list = await tasks.watchTasks('toy-default').first;
    expect(list.length, 1);
    expect(list.single.title, 'Toý mekanyny saýla');
    expect(list.single.isDone, isFalse);
  });

  test('open tasks sort before done ones', () async {
    final aId = await tasks.addTask(toyId: 'toy-default', title: 'A');
    await tasks.addTask(toyId: 'toy-default', title: 'B');
    await tasks.setDone(aId, true);

    final list = await tasks.watchTasks('toy-default').first;
    expect(list.map((t) => t.title).toList(), ['B', 'A']);
    expect(list.last.isDone, isTrue);
  });

  test('deleteTask removes the row', () async {
    final id = await tasks.addTask(toyId: 'toy-default', title: 'Geçiji');
    await tasks.deleteTask(id);
    expect(await tasks.watchTasks('toy-default').first, isEmpty);
  });

  test('tasks are scoped to their toý', () async {
    await tasks.addTask(toyId: 'toy-default', title: 'X');
    expect((await tasks.watchTasks('toy-default').first).length, 1);
    expect((await tasks.watchTasks('toy-other').first).length, 0);
  });
}

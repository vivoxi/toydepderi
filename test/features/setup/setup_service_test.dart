import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/setup/data/setup_service.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';

void main() {
  late AppDatabase db;
  late SetupService setup;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    setup = SetupService(db);
  });
  tearDown(() async => db.close());

  Future<List<EventRow>> events() => (db.select(db.events)
        ..where((e) => e.toyId.equals('toy-default'))
        ..orderBy([(e) => OrderingTerm(expression: e.sortOrder)]))
      .get();

  test('wedding keeps the seeded 4-event template and stamps the kind', () async {
    await setup.applyPreset(
        toyId: 'toy-default', preset: presetById('wedding')!);

    final rows = await events();
    expect(rows.length, 4);
    final toy = await (db.select(db.toys)
          ..where((t) => t.id.equals('toy-default')))
        .getSingle();
    expect(toy.celebrationKind, 'wedding');
  });

  test('a feast preset replaces events + categories and stamps the kind',
      () async {
    await setup.applyPreset(
        toyId: 'toy-default', preset: presetById('sunnet')!);

    final rows = await events();
    expect(rows.length, 1);
    expect(rows.single.name, 'Sünnet toýy');

    final cats = await (db.select(db.budgetCategories)
          ..where((c) => c.toyId.equals('toy-default')))
        .get();
    expect(cats.length, 7);
    expect(cats.any((c) => c.name == 'Çadyr'), isTrue);
    expect(cats.any((c) => c.name == 'Sowgatlar'), isFalse);

    final toy = await (db.select(db.toys)
          ..where((t) => t.id.equals('toy-default')))
        .getSingle();
    expect(toy.celebrationKind, 'sunnet');
  });
}

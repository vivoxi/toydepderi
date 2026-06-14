import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';
import 'package:uuid/uuid.dart';

/// Configures an unconfigured toý from a chosen preset: stamps celebrationKind
/// and, for any non-wedding preset, replaces the pre-seeded wedding template
/// with the preset's events + budget categories.
class SetupService {
  final AppDatabase _db;
  SetupService(this._db);

  static const _uuid = Uuid();

  Future<void> applyPreset({
    required String toyId,
    required CelebrationPreset preset,
  }) async {
    await _db.transaction(() async {
      final now = DateTime.now();

      if (preset.id != 'wedding') {
        await (_db.delete(_db.events)..where((e) => e.toyId.equals(toyId))).go();
        await (_db.delete(_db.budgetCategories)
              ..where((c) => c.toyId.equals(toyId)))
            .go();

        for (var i = 0; i < preset.events.length; i++) {
          final pe = preset.events[i];
          await _db.into(_db.events).insert(EventsCompanion.insert(
                id: _uuid.v4(),
                toyId: toyId,
                name: pe.name,
                side: Value(pe.side),
                sortOrder: Value(i + 1),
                createdAt: now,
                updatedAt: now,
              ));
        }

        for (var i = 0; i < preset.categories.length; i++) {
          await _db.into(_db.budgetCategories).insert(
                BudgetCategoriesCompanion.insert(
                  id: _uuid.v4(),
                  toyId: toyId,
                  name: preset.categories[i].name,
                  sortOrder: Value(i + 1),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      }

      await (_db.update(_db.toys)..where((t) => t.id.equals(toyId))).write(
        ToysCompanion(
          celebrationKind: Value(preset.id),
          updatedAt: Value(now),
        ),
      );
    });
  }
}

final setupServiceProvider = Provider<SetupService>((ref) {
  return SetupService(ref.watch(appDatabaseProvider));
});

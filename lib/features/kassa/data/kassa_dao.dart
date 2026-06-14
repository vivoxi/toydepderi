import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';

part 'kassa_dao.g.dart';

/// CRUD for manual cash adjustments (the only *stored* kassa rows — all other
/// cash movements are derived from payments/expenses).
@DriftAccessor(tables: [CashAdjustments])
class KassaDao extends DatabaseAccessor<AppDatabase> with _$KassaDaoMixin {
  KassaDao(super.db);

  /// Active (non-deleted) adjustments, newest first.
  Stream<List<CashAdjustmentRow>> watchActive() {
    return (select(cashAdjustments)
          ..where((a) => a.isDeleted.equals(false))
          ..orderBy([(a) => OrderingTerm.desc(a.adjustmentDate)]))
        .watch();
  }

  Future<void> upsert(CashAdjustmentsCompanion adjustment) async {
    await into(cashAdjustments).insertOnConflictUpdate(adjustment);
  }

  Future<CashAdjustmentRow?> getById(String id) {
    return (select(cashAdjustments)..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  /// Soft-delete (recoverable). The kassa derivation excludes deleted rows.
  Future<void> softDelete(String id) async {
    await (update(cashAdjustments)..where((a) => a.id.equals(id))).write(
      CashAdjustmentsCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';

part 'quick_capture_dao.g.dart';

@DriftAccessor(tables: [QuickCaptures])
class QuickCaptureDao extends DatabaseAccessor<AppDatabase>
    with _$QuickCaptureDaoMixin {
  QuickCaptureDao(super.db);

  Stream<List<QuickCaptureRow>> watchAll() {
    return (select(quickCaptures)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<QuickCaptureRow>> watchPending() {
    return (select(quickCaptures)
          ..where((t) => t.isDeleted.equals(false) & t.status.equals('pending'))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Stream<int> pendingCountStream() {
    final countExpr = quickCaptures.id.count();
    return (selectOnly(quickCaptures)
          ..addColumns([countExpr])
          ..where(quickCaptures.isDeleted.equals(false) &
              quickCaptures.status.equals('pending')))
        .map((row) => row.read(countExpr)!)
        .watchSingle();
  }

  Future<void> upsert(QuickCapturesCompanion capture) async {
    await into(quickCaptures).insertOnConflictUpdate(capture);
  }

  Future<void> markDone(
    String id, {
    required String linkedRecordId,
    required String linkedRecordType,
  }) async {
    await (update(quickCaptures)..where((t) => t.id.equals(id))).write(
      QuickCapturesCompanion(
        status: const Value('done'),
        linkedRecordId: Value(linkedRecordId),
        linkedRecordType: Value(linkedRecordType),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> softDelete(String id) async {
    final capture = await getById(id);
    await (update(quickCaptures)..where((t) => t.id.equals(id))).write(
      QuickCapturesCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    final filePath = capture?.filePath;
    if (filePath != null) {
      try {
        final file = File(filePath);
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // The metadata deletion remains valid when media is already missing or
        // the platform refuses cleanup.
      }
    }
  }

  Future<QuickCaptureRow?> getById(String id) async {
    return (select(quickCaptures)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }
}

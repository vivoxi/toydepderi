import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/inbox/data/quick_capture_dao.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  group('QuickCaptureDao', () {
    test('creates and lists pending captures', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = QuickCaptureDao(db);

      final now = DateTime.utc(2026, 1, 1, 10);
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'cap-1',
        kind: 'voice',
        filePath: '/captures/voice/cap-1.m4a',
        durationMs: const Value(12000),
        createdAt: now,
        updatedAt: now,
      ));
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'cap-2',
        kind: 'photo',
        filePath: '/captures/photo/cap-2.jpg',
        createdAt: now,
        updatedAt: now,
      ));

      final pending = await dao.watchPending().first;
      expect(pending, hasLength(2));
      expect(pending.map((r) => r.id), containsAll(['cap-1', 'cap-2']));
    });

    test('pending query excludes done and deleted captures', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = QuickCaptureDao(db);

      final now = DateTime.utc(2026, 1, 1, 10);
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'pending',
        kind: 'voice',
        filePath: '/a.m4a',
        createdAt: now,
        updatedAt: now,
      ));
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'done',
        kind: 'voice',
        filePath: '/b.m4a',
        status: const Value('done'),
        createdAt: now,
        updatedAt: now,
      ));
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'deleted',
        kind: 'voice',
        filePath: '/c.m4a',
        isDeleted: const Value(true),
        createdAt: now,
        updatedAt: now,
      ));

      final pending = await dao.watchPending().first;
      expect(pending.map((r) => r.id), equals(['pending']));
    });

    test('markDone links to a record and sets status=done', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = QuickCaptureDao(db);

      final now = DateTime.utc(2026, 1, 1, 10);
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'cap-1',
        kind: 'voice',
        filePath: '/a.m4a',
        createdAt: now,
        updatedAt: now,
      ));

      await dao.markDone('cap-1',
          linkedRecordId: 'entry-99', linkedRecordType: 'entry');

      final all = await dao.watchAll().first;
      final row = all.firstWhere((r) => r.id == 'cap-1');
      expect(row.status, equals('done'));
      expect(row.linkedRecordId, equals('entry-99'));
      expect(row.linkedRecordType, equals('entry'));
    });

    test('softDelete excludes row and removes its media file', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = QuickCaptureDao(db);
      final dir = Directory.systemTemp.createTempSync('capture_delete_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final media = File('${dir.path}/cap-1.m4a')..writeAsBytesSync([1, 2, 3]);

      final now = DateTime.utc(2026, 1, 1, 10);
      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'cap-1',
        kind: 'voice',
        filePath: media.path,
        durationMs: const Value(1000),
        createdAt: now,
        updatedAt: now,
      ));

      await dao.softDelete('cap-1');

      final pending = await dao.watchPending().first;
      expect(pending, isEmpty);
      expect(media.existsSync(), isFalse);
    });

    test('pendingCountStream emits correct count', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      final dao = QuickCaptureDao(db);

      final now = DateTime.utc(2026, 1, 1, 10);
      expect(await dao.pendingCountStream().first, equals(0));

      await dao.upsert(QuickCapturesCompanion.insert(
        id: 'cap-1',
        kind: 'voice',
        filePath: '/a.m4a',
        createdAt: now,
        updatedAt: now,
      ));
      expect(await dao.pendingCountStream().first, equals(1));

      await dao.markDone('cap-1',
          linkedRecordId: 'e1', linkedRecordType: 'entry');
      expect(await dao.pendingCountStream().first, equals(0));
    });
  });
}

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/backup_service.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  test(
      'wipeLocalData clears user data + attachment files, keeps presets/settings',
      () async {
    final db = _memoryDb();
    final now = DateTime.utc(2026, 1, 1, 9);
    addTearDown(db.close);

    // A real on-disk attachment file the wipe must delete.
    final tempDir = await Directory.systemTemp.createTemp('wipe_test');
    addTearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });
    final attachmentFile = File('${tempDir.path}/receipt.jpg');
    await attachmentFile.writeAsBytes([1, 2, 3, 4]);

    // Seed a contact + entry + payment + attachment.
    await db.into(db.contacts).insert(ContactsCompanion(
          id: const Value('c1'),
          name: const Value('Kerim'),
          type: const Value('both'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ));
    await db.into(db.entries).insert(EntriesCompanion(
          id: const Value('e1'),
          contactId: const Value('c1'),
          entryType: const Value('receivable'),
          amount: const Value(10000),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(10000),
          amountUsd: const Value(500),
          settlementType: const Value('due'),
          entryDate: Value(now),
          status: const Value('open'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ));
    await db.into(db.payments).insert(PaymentsCompanion(
          id: const Value('p1'),
          contactId: const Value('c1'),
          paymentDirection: const Value('received'),
          amount: const Value(5000),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(5000),
          amountUsd: const Value(250),
          method: const Value('cash'),
          paymentDate: Value(now),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ));
    await db.into(db.recordAttachments).insert(RecordAttachmentsCompanion(
          id: const Value('a1'),
          recordType: const Value('entry'),
          recordId: const Value('e1'),
          kind: const Value('image'),
          fileName: const Value('receipt.jpg'),
          filePath: Value(attachmentFile.path),
          fileSize: const Value(4),
          createdAt: Value(now),
        ));

    // Presets are seeded on DB open — capture how many, to assert they survive.
    final presetsBefore = await db.select(db.expenseCategories).get();
    expect(presetsBefore, isNotEmpty);

    await BackupService(db).wipeLocalData();

    // User data is gone.
    expect(await db.select(db.contacts).get(), isEmpty);
    expect(await db.select(db.entries).get(), isEmpty);
    expect(await db.select(db.payments).get(), isEmpty);
    expect(await db.select(db.recordAttachments).get(), isEmpty);

    // The attachment file is deleted from disk.
    expect(attachmentFile.existsSync(), isFalse);

    // Expense-category presets are kept so the app stays usable.
    expect(await db.select(db.expenseCategories).get(),
        hasLength(presetsBefore.length));
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/backup_service.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

DateTime _dt(int day, int hour) => DateTime.utc(2026, 1, day, hour);

Future<void> _seedBackupData(AppDatabase db) async {
  await db.into(db.contacts).insert(
        ContactsCompanion(
          id: const Value('contact-1'),
          name: const Value('Round Trip Contact'),
          phone: const Value('+99361111111'),
          type: const Value('both'),
          note: const Value('seeded contact'),
          isFavorite: const Value(true),
          createdAt: Value(_dt(1, 9)),
          updatedAt: Value(_dt(2, 9)),
          localUpdatedAt: Value(_dt(2, 10)),
        ),
      );

  await db.into(db.entries).insert(
        EntriesCompanion(
          id: const Value('entry-1'),
          contactId: const Value('contact-1'),
          entryType: const Value('receivable'),
          amount: const Value(10050),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(10050),
          amountUsd: const Value(503),
          settlementType: const Value('due'),
          entryDate: Value(_dt(3, 9)),
          dueDate: Value(_dt(10, 9)),
          note: const Value('seeded entry'),
          status: const Value('partial'),
          createdAt: Value(_dt(3, 8)),
          updatedAt: Value(_dt(4, 8)),
          localUpdatedAt: Value(_dt(4, 9)),
        ),
      );

  await db.into(db.entries).insert(
        EntriesCompanion(
          id: const Value('walk-in-sale'),
          contactId: const Value(null),
          entryType: const Value('receivable'),
          amount: const Value(2500),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(2500),
          amountUsd: const Value(125),
          settlementType: const Value('cash'),
          entryDate: Value(_dt(3, 10)),
          status: const Value('closed'),
          createdAt: Value(_dt(3, 10)),
          updatedAt: Value(_dt(4, 10)),
          localUpdatedAt: Value(_dt(4, 11)),
        ),
      );

  await db.into(db.payments).insert(
        PaymentsCompanion(
          id: const Value('payment-1'),
          contactId: const Value('contact-1'),
          paymentDirection: const Value('received'),
          amount: const Value(15000),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(15000),
          amountUsd: const Value(750),
          method: const Value('cash'),
          paymentDate: Value(_dt(5, 9)),
          note: const Value('seeded payment'),
          createdAt: Value(_dt(5, 8)),
          updatedAt: Value(_dt(6, 8)),
          localUpdatedAt: Value(_dt(6, 9)),
        ),
      );

  await db.into(db.paymentAllocations).insert(
        PaymentAllocationsCompanion(
          id: const Value('allocation-1'),
          paymentId: const Value('payment-1'),
          entryId: const Value('entry-1'),
          appliedAmountEntryCurrency: const Value(7500),
          appliedAmountTmt: const Value(7500),
          appliedAmountUsd: const Value(375),
          appliedRate: const Value(20),
          createdAt: Value(_dt(5, 10)),
        ),
      );

  await db.into(db.creditBalances).insert(
        CreditBalancesCompanion(
          id: const Value('credit-1'),
          contactId: const Value('contact-1'),
          sourcePaymentId: const Value('payment-1'),
          currency: const Value('TMT'),
          rate: const Value(20),
          originalAmount: const Value(7500),
          remainingAmount: const Value(7500),
          amountTmt: const Value(7500),
          amountUsd: const Value(375),
          creditType: const Value('overpayment'),
          status: const Value('open'),
          createdAt: Value(_dt(5, 11)),
          updatedAt: Value(_dt(6, 11)),
        ),
      );

  await db.into(db.appSettings).insert(
        const AppSettingsCompanion(
          id: Value(1),
          displayCurrency: Value('USD'),
          defaultCurrency: Value('TMT'),
          defaultRate: Value(20),
          pinEnabled: Value(false),
          autoApplyCreditBalance: Value(true),
          language: Value('tk'),
          cloudEnabled: Value(true),
          userName: Value('Aman'),
        ),
      );

  await db.into(db.quickCaptures).insert(
        QuickCapturesCompanion(
          id: const Value('capture-1'),
          kind: const Value('voice'),
          filePath: const Value('/captures/voice/capture-1.m4a'),
          durationMs: const Value(12000),
          note: const Value('seeded capture'),
          createdAt: Value(_dt(7, 8)),
          updatedAt: Value(_dt(7, 9)),
        ),
      );
}

Future<Map<String, List<Map<String, dynamic>>>> _snapshot(
    AppDatabase db) async {
  Future<List<Map<String, dynamic>>> contacts() async =>
      ((db.select(db.contacts))..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> entries() async =>
      ((db.select(db.entries))..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> payments() async =>
      ((db.select(db.payments))..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> allocations() async =>
      ((db.select(db.paymentAllocations))
            ..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> credits() async =>
      ((db.select(db.creditBalances))
            ..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> settings() async =>
      ((db.select(db.appSettings))
            ..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> expenseCategories() async =>
      ((db.select(db.expenseCategories))
            ..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> expenses() async =>
      ((db.select(db.expenses))..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> cashAdjustments() async =>
      ((db.select(db.cashAdjustments))
            ..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  Future<List<Map<String, dynamic>>> quickCaptures() async =>
      ((db.select(db.quickCaptures))
            ..orderBy([(row) => OrderingTerm.asc(row.id)]))
          .get()
          .then((rows) => rows.map((row) => row.toJson()).toList());

  return {
    'contacts': await contacts(),
    'entries': await entries(),
    'payments': await payments(),
    'payment_allocations': await allocations(),
    'credit_balances': await credits(),
    'app_settings': await settings(),
    'expense_categories': await expenseCategories(),
    'expenses': await expenses(),
    'cash_adjustments': await cashAdjustments(),
    'quick_captures': await quickCaptures(),
  };
}

void main() {
  test('BackupService export/import round-trips every exported table',
      () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    });

    final sourceDb = _memoryDb();
    final importedDb = _memoryDb();
    addTearDown(sourceDb.close);
    addTearDown(importedDb.close);

    await _seedBackupData(sourceDb);
    final before = await _snapshot(sourceDb);

    final json = await BackupService(sourceDb, appVersion: 'test-version')
        .buildJsonString();
    await BackupService(importedDb, appVersion: 'test-version')
        .importJson(json);

    expect(await _snapshot(importedDb), before);
  });

  test('export/import preserves cascadeDeleted on entries and payments',
      () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    });

    final sourceDb = _memoryDb();
    final importedDb = _memoryDb();
    addTearDown(sourceDb.close);
    addTearDown(importedDb.close);

    // A contact soft-deleted with its ledger: cascade-deleted rows must keep
    // the cascadeDeleted flag through a backup round-trip so a later contact
    // restore can revive exactly that set.
    await sourceDb.into(sourceDb.contacts).insert(
          ContactsCompanion(
            id: const Value('contact-cascade'),
            name: const Value('Cascade Contact'),
            type: const Value('both'),
            isDeleted: const Value(true),
            deletedAt: Value(_dt(7, 9)),
            createdAt: Value(_dt(1, 9)),
            updatedAt: Value(_dt(7, 9)),
            localUpdatedAt: Value(_dt(7, 10)),
          ),
        );
    await sourceDb.into(sourceDb.entries).insert(
          EntriesCompanion(
            id: const Value('entry-cascade'),
            contactId: const Value('contact-cascade'),
            entryType: const Value('receivable'),
            amount: const Value(5000),
            currency: const Value('TMT'),
            rate: const Value(20),
            amountTmt: const Value(5000),
            amountUsd: const Value(250),
            settlementType: const Value('due'),
            entryDate: Value(_dt(3, 9)),
            status: const Value('open'),
            isDeleted: const Value(true),
            deletedAt: Value(_dt(7, 9)),
            cascadeDeleted: const Value(true),
            createdAt: Value(_dt(3, 8)),
            updatedAt: Value(_dt(7, 9)),
            localUpdatedAt: Value(_dt(7, 10)),
          ),
        );
    await sourceDb.into(sourceDb.payments).insert(
          PaymentsCompanion(
            id: const Value('payment-cascade'),
            contactId: const Value('contact-cascade'),
            paymentDirection: const Value('received'),
            amount: const Value(3000),
            currency: const Value('TMT'),
            rate: const Value(20),
            amountTmt: const Value(3000),
            amountUsd: const Value(150),
            method: const Value('cash'),
            paymentDate: Value(_dt(5, 9)),
            isDeleted: const Value(true),
            deletedAt: Value(_dt(7, 9)),
            cascadeDeleted: const Value(true),
            createdAt: Value(_dt(5, 8)),
            updatedAt: Value(_dt(7, 9)),
            localUpdatedAt: Value(_dt(7, 10)),
          ),
        );

    final json = await BackupService(sourceDb, appVersion: 'test-version')
        .buildJsonString();
    await BackupService(importedDb, appVersion: 'test-version')
        .importJson(json);

    final entry = await (importedDb.select(importedDb.entries)
          ..where((e) => e.id.equals('entry-cascade')))
        .getSingle();
    final payment = await (importedDb.select(importedDb.payments)
          ..where((p) => p.id.equals('payment-cascade')))
        .getSingle();

    expect(entry.cascadeDeleted, isTrue);
    expect(payment.cascadeDeleted, isTrue);
  });

  test('import defaults cascadeDeleted to false for legacy backups without it',
      () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    });

    final importedDb = _memoryDb();
    addTearDown(importedDb.close);

    // A legacy (v1/v2) backup whose entry/payment rows predate the
    // cascade_deleted key. Import must not crash and must default to false.
    const legacyJson = '''
{
  "schema_version": 2,
  "data": {
    "contacts": [
      {
        "id": "c1",
        "name": "Legacy",
        "type": "both",
        "is_favorite": false,
        "is_deleted": false,
        "created_at": "2026-01-01T00:00:00.000Z",
        "updated_at": "2026-01-01T00:00:00.000Z",
        "local_updated_at": "2026-01-01T00:00:00.000Z"
      }
    ],
    "entries": [
      {
        "id": "e1",
        "contact_id": "c1",
        "entry_type": "receivable",
        "amount": 5000,
        "currency": "TMT",
        "rate": 20,
        "amount_tmt": 5000,
        "amount_usd": 250,
        "settlement_type": "due",
        "entry_date": "2026-01-03T00:00:00.000Z",
        "status": "open",
        "is_deleted": false,
        "created_at": "2026-01-03T00:00:00.000Z",
        "updated_at": "2026-01-03T00:00:00.000Z",
        "local_updated_at": "2026-01-03T00:00:00.000Z"
      }
    ]
  }
}
''';

    await BackupService(importedDb, appVersion: 'test-version')
        .importJson(legacyJson);

    final entry = await (importedDb.select(importedDb.entries)
          ..where((e) => e.id.equals('e1')))
        .getSingle();
    expect(entry.cascadeDeleted, isFalse);
  });

  test('export/import round-trips cash_adjustments and kassa settings',
      () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    });

    final sourceDb = _memoryDb();
    final importedDb = _memoryDb();
    addTearDown(sourceDb.close);
    addTearDown(importedDb.close);

    // Non-default kassa settings.
    await sourceDb.into(sourceDb.appSettings).insertOnConflictUpdate(
          const AppSettingsCompanion(
            id: Value(1),
            kassaEnabled: Value(false),
            openingCashTmt: Value(123456),
          ),
        );

    await sourceDb.into(sourceDb.cashAdjustments).insert(
          CashAdjustmentsCompanion(
            id: const Value('adj-in'),
            direction: const Value('in'),
            rate: const Value(1),
            amountTmt: const Value(20000),
            amountUsd: const Value(0),
            adjustmentDate: Value(_dt(5, 9)),
            note: const Value('walk-in cash sale'),
            createdAt: Value(_dt(5, 8)),
            updatedAt: Value(_dt(5, 9)),
          ),
        );
    await sourceDb.into(sourceDb.cashAdjustments).insert(
          CashAdjustmentsCompanion(
            id: const Value('adj-out'),
            direction: const Value('out'),
            rate: const Value(1),
            amountTmt: const Value(5000),
            amountUsd: const Value(0),
            adjustmentDate: Value(_dt(6, 9)),
            createdAt: Value(_dt(6, 8)),
            updatedAt: Value(_dt(6, 9)),
          ),
        );

    final before = await _snapshot(sourceDb);

    final json = await BackupService(sourceDb, appVersion: 'test-version')
        .buildJsonString();
    await BackupService(importedDb, appVersion: 'test-version')
        .importJson(json);

    expect(await _snapshot(importedDb), before);

    final settings =
        await importedDb.select(importedDb.appSettings).getSingle();
    expect(settings.kassaEnabled, isFalse);
    expect(settings.openingCashTmt, 123456);
  });

  test('export/import round-trips expenses and expense_categories', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    });

    final sourceDb = _memoryDb();
    final importedDb = _memoryDb();
    addTearDown(sourceDb.close);
    addTearDown(importedDb.close);

    // Seed a custom expense category and expenses
    await sourceDb.into(sourceDb.expenseCategories).insert(
          ExpenseCategoriesCompanion(
            id: const Value('cat-custom-1'),
            customName: const Value('Office Supplies'),
            createdAt: Value(_dt(1, 9)),
            updatedAt: Value(_dt(2, 9)),
            localUpdatedAt: Value(_dt(2, 10)),
          ),
        );

    await sourceDb.into(sourceDb.expenseCategories).insert(
          ExpenseCategoriesCompanion(
            id: const Value('cat-preset-1'),
            presetKey: const Value('rent'),
            createdAt: Value(_dt(1, 9)),
            updatedAt: Value(_dt(2, 9)),
            localUpdatedAt: Value(_dt(2, 10)),
          ),
        );

    await sourceDb.into(sourceDb.expenses).insert(
          ExpensesCompanion(
            id: const Value('exp-1'),
            categoryId: const Value('cat-custom-1'),
            amount: const Value(25000),
            currency: const Value('TMT'),
            rate: const Value(20),
            amountTmt: const Value(25000),
            amountUsd: const Value(1250),
            method: const Value('cash'),
            paidFromCash: const Value(true),
            expenseDate: Value(_dt(5, 9)),
            note: const Value('Office supplies purchase'),
            createdAt: Value(_dt(5, 8)),
            updatedAt: Value(_dt(5, 9)),
            localUpdatedAt: Value(_dt(5, 10)),
          ),
        );

    await sourceDb.into(sourceDb.expenses).insert(
          ExpensesCompanion(
            id: const Value('exp-2'),
            categoryId: const Value('cat-preset-1'),
            amount: const Value(50000),
            currency: const Value('TMT'),
            rate: const Value(20),
            amountTmt: const Value(50000),
            amountUsd: const Value(2500),
            method: const Value('bank'),
            paidFromCash: const Value(false),
            expenseDate: Value(_dt(6, 9)),
            note: const Value('Monthly rent'),
            createdAt: Value(_dt(6, 8)),
            updatedAt: Value(_dt(6, 9)),
            localUpdatedAt: Value(_dt(6, 10)),
          ),
        );

    final before = await _snapshot(sourceDb);

    final json = await BackupService(sourceDb, appVersion: 'test-version')
        .buildJsonString();
    await BackupService(importedDb, appVersion: 'test-version')
        .importJson(json);

    expect(await _snapshot(importedDb), before);
  });

  test('import handles old backups without expenses/categories gracefully',
      () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    });

    final importedDb = _memoryDb();
    addTearDown(importedDb.close);

    await importedDb.into(importedDb.quickCaptures).insert(
          QuickCapturesCompanion(
            id: const Value('capture-before-restore'),
            kind: const Value('photo'),
            filePath: const Value('/captures/photo/old.jpg'),
            createdAt: Value(_dt(1, 8)),
            updatedAt: Value(_dt(1, 9)),
          ),
        );

    // A v3 backup without newer table keys should import without error and
    // leave those tables empty.
    const oldV3Json = '''
{
  "schema_version": 3,
  "data": {
    "contacts": [
      {
        "id": "c1",
        "name": "Test Contact",
        "type": "both",
        "is_favorite": false,
        "is_deleted": false,
        "created_at": "2026-01-01T00:00:00.000Z",
        "updated_at": "2026-01-01T00:00:00.000Z",
        "local_updated_at": "2026-01-01T00:00:00.000Z"
      }
    ]
  }
}
''';

    await BackupService(importedDb, appVersion: 'test-version')
        .importJson(oldV3Json);

    final categories =
        await importedDb.select(importedDb.expenseCategories).get();
    final expenses = await importedDb.select(importedDb.expenses).get();
    final quickCaptures =
        await importedDb.select(importedDb.quickCaptures).get();

    expect(categories, isEmpty);
    expect(expenses, isEmpty);
    expect(quickCaptures, isEmpty);
  });

  group('record attachments (ZIP backup)', () {
    Future<File> seedAttachment(AppDatabase db, Directory dir) async {
      final sourceFile = File('${dir.path}/receipt.txt');
      await sourceFile.writeAsString('receipt contents');
      await db.into(db.recordAttachments).insert(
            RecordAttachmentsCompanion.insert(
              id: 'attachment-1',
              recordType: 'entry',
              recordId: 'entry-1',
              kind: 'document',
              fileName: 'receipt.txt',
              filePath: sourceFile.path,
              mimeType: const Value('text/plain'),
              fileSize: await sourceFile.length(),
              createdAt: _dt(1, 12),
            ),
          );
      return sourceFile;
    }

    test('ZIP carries manifest.json, data.json and raw attachment files',
        () async {
      final sourceDb = _memoryDb();
      final temp = await Directory.systemTemp.createTemp('att_zip_');
      addTearDown(sourceDb.close);
      addTearDown(() => temp.delete(recursive: true));
      await seedAttachment(sourceDb, temp);

      final zip = await BackupService(
        sourceDb,
        appVersion: 'test',
        temporaryDirectoryLoader: () async => temp,
      ).buildZipFile();

      final archive = ZipDecoder().decodeBytes(await zip.readAsBytes());
      final names = archive.files.map((f) => f.name).toList();
      expect(names, contains('manifest.json'));
      expect(names, contains('data.json'));
      expect(names.any((n) => n.startsWith('attachments/')), isTrue);

      final attEntry =
          archive.files.firstWhere((f) => f.name.startsWith('attachments/'));
      expect(utf8.decode(attEntry.content as List<int>), 'receipt contents');

      // data.json must reference zip_path, never embed base64 bytes.
      final dataStr =
          utf8.decode(archive.findFile('data.json')!.content as List<int>);
      expect(dataStr.contains('data_base64'), isFalse);
      expect(dataStr.contains('zip_path'), isTrue);
    });

    test('ZIP round-trips attachment files to a fresh local path', () async {
      final sourceDb = _memoryDb();
      final importedDb = _memoryDb();
      final temp = await Directory.systemTemp.createTemp('att_zip_src_');
      final restoreRoot =
          await Directory.systemTemp.createTemp('att_zip_restore_');
      addTearDown(sourceDb.close);
      addTearDown(importedDb.close);
      addTearDown(() => temp.delete(recursive: true));
      addTearDown(() => restoreRoot.delete(recursive: true));
      final sourceFile = await seedAttachment(sourceDb, temp);

      final zip = await BackupService(
        sourceDb,
        appVersion: 'test',
        temporaryDirectoryLoader: () async => temp,
      ).buildZipFile();
      await BackupService(
        importedDb,
        appVersion: 'test',
        documentsDirectoryLoader: () async => restoreRoot,
        temporaryDirectoryLoader: () async => temp,
      ).importZip(zip.path);

      final restored =
          await importedDb.select(importedDb.recordAttachments).getSingle();
      expect(restored.filePath, isNot(sourceFile.path));
      expect(await File(restored.filePath).readAsString(), 'receipt contents');
    });

    test('cloud/legacy JSON omits attachment bytes and skips attachment rows',
        () async {
      final sourceDb = _memoryDb();
      final importedDb = _memoryDb();
      final temp = await Directory.systemTemp.createTemp('att_json_');
      final restoreRoot =
          await Directory.systemTemp.createTemp('att_json_restore_');
      addTearDown(sourceDb.close);
      addTearDown(importedDb.close);
      addTearDown(() => temp.delete(recursive: true));
      addTearDown(() => restoreRoot.delete(recursive: true));
      await seedAttachment(sourceDb, temp);

      final json =
          await BackupService(sourceDb, appVersion: 'test').buildJsonString();
      expect(json.contains('data_base64'), isFalse);

      await BackupService(
        importedDb,
        appVersion: 'test',
        documentsDirectoryLoader: () async => restoreRoot,
      ).importJson(json);

      // Data-only JSON carries metadata but no bytes, so the row is not
      // restored as a dangling reference.
      final rows = await importedDb.select(importedDb.recordAttachments).get();
      expect(rows, isEmpty);
    });

    test('ZIP restore rejects zip-slip path-traversal entries', () async {
      final db = _memoryDb();
      final temp = await Directory.systemTemp.createTemp('att_evil_');
      final restoreRoot =
          await Directory.systemTemp.createTemp('att_evil_restore_');
      addTearDown(db.close);
      addTearDown(() => temp.delete(recursive: true));
      addTearDown(() => restoreRoot.delete(recursive: true));

      final dataJson = jsonEncode({
        'schema_version': 7,
        'data': {
          'record_attachments': [
            {
              'id': 'a1',
              'record_type': 'entry',
              'record_id': 'e1',
              'kind': 'document',
              'file_name': 'x.txt',
              'file_size': 4,
              'created_at': '2026-01-01T00:00:00.000Z',
              'zip_path': 'attachments/entry/e1/a1.txt',
            }
          ],
        },
      });
      final archive = Archive();
      final dataBytes = utf8.encode(dataJson);
      archive.addFile(ArchiveFile('data.json', dataBytes.length, dataBytes));
      final evil = utf8.encode('evil');
      archive.addFile(
          ArchiveFile('attachments/../../evil.txt', evil.length, evil));
      final zipFile = File('${temp.path}/evil.zip');
      await zipFile.writeAsBytes(ZipEncoder().encode(archive)!);

      await expectLater(
        BackupService(
          db,
          appVersion: 'test',
          documentsDirectoryLoader: () async => restoreRoot,
        ).importZip(zipFile.path),
        throwsA(isA<BackupParseException>()),
      );
    });

    test('ZIP restore cleans up extracted files when the import fails',
        () async {
      final db = _memoryDb();
      final temp = await Directory.systemTemp.createTemp('att_fail_');
      final restoreRoot =
          await Directory.systemTemp.createTemp('att_fail_restore_');
      addTearDown(db.close);
      addTearDown(() => temp.delete(recursive: true));
      addTearDown(() => restoreRoot.delete(recursive: true));

      // A valid attachment entry (extracts fine) alongside a malformed entry
      // row that throws during the DB insert, after extraction.
      final dataJson = jsonEncode({
        'schema_version': 7,
        'data': {
          'entries': [
            {'id': 'broken'} // missing required fields → throws on insert
          ],
          'record_attachments': [
            {
              'id': 'a1',
              'record_type': 'entry',
              'record_id': 'e1',
              'kind': 'document',
              'file_name': 'x.txt',
              'file_size': 4,
              'created_at': '2026-01-01T00:00:00.000Z',
              'zip_path': 'attachments/entry/e1/a1.txt',
            }
          ],
        },
      });
      final archive = Archive();
      final dataBytes = utf8.encode(dataJson);
      archive.addFile(ArchiveFile('data.json', dataBytes.length, dataBytes));
      final fileBytes = utf8.encode('data');
      archive.addFile(ArchiveFile(
          'attachments/entry/e1/a1.txt', fileBytes.length, fileBytes));
      final zipFile = File('${temp.path}/partial.zip');
      await zipFile.writeAsBytes(ZipEncoder().encode(archive)!);

      await expectLater(
        BackupService(
          db,
          appVersion: 'test',
          documentsDirectoryLoader: () async => restoreRoot,
        ).importZip(zipFile.path),
        throwsA(anything),
      );

      // No extracted attachment files should survive a failed restore.
      final attachmentsDir = Directory('${restoreRoot.path}/record_attachments');
      final leftovers =
          attachmentsDir.existsSync() ? attachmentsDir.listSync() : const [];
      expect(leftovers, isEmpty);
    });
  });

  group('previewFromJson', () {
    test('reports schema version, app version, date and per-table counts',
        () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(() {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
      });

      final db = _memoryDb();
      addTearDown(db.close);
      await _seedBackupData(db);

      final service = BackupService(db, appVersion: 'test-version');
      final json = await service.buildJsonString();
      final preview = service.previewFromJson(json);

      expect(preview.schemaVersion, BackupService.kBackupSchemaVersion);
      expect(preview.appVersion, 'test-version');
      expect(preview.exportedAt, isA<DateTime>());
      expect(preview.contacts, 1);
      expect(preview.entries, 2);
      expect(preview.payments, 1);
      expect(preview.creditBalances, 1);
      expect(preview.expenses, 0);
    });

    test('does NOT modify the database', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(() {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
      });

      final db = _memoryDb();
      addTearDown(db.close);
      await _seedBackupData(db);
      final before = await _snapshot(db);

      // A valid backup from a *different* database. Previewing it must not
      // touch the current data — only importJson is destructive.
      final otherDb = _memoryDb();
      addTearDown(otherDb.close);
      final foreignJson =
          await BackupService(otherDb, appVersion: 'test-version')
              .buildJsonString();

      BackupService(db, appVersion: 'test-version')
          .previewFromJson(foreignJson);

      expect(await _snapshot(db), before);
    });

    test('throws BackupVersionException when backup is newer than app', () {
      final db = _memoryDb();
      addTearDown(db.close);
      const tooNew = '{"schema_version": 9999, "data": {}}';
      expect(
        () => BackupService(db, appVersion: 'test-version')
            .previewFromJson(tooNew),
        throwsA(isA<BackupVersionException>()),
      );
    });

    test('throws BackupParseException on malformed JSON', () {
      final db = _memoryDb();
      addTearDown(db.close);
      expect(
        () => BackupService(db, appVersion: 'test-version')
            .previewFromJson('not json {'),
        throwsA(isA<BackupParseException>()),
      );
    });

    test('throws BackupParseException on checksum mismatch', () {
      final db = _memoryDb();
      addTearDown(db.close);
      const tampered =
          '{"schema_version": 4, "checksum_sha256": "deadbeef", "data": {"contacts": []}}';
      expect(
        () => BackupService(db, appVersion: 'test-version')
            .previewFromJson(tampered),
        throwsA(isA<BackupParseException>()),
      );
    });
  });
}

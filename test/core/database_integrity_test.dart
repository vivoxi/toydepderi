import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

DateTime _dt(int hour) => DateTime.utc(2026, 1, 1, hour);

Future<void> _seedContact(AppDatabase db) async {
  await db.into(db.contacts).insert(
        ContactsCompanion(
          id: const Value('contact-1'),
          name: const Value('Integrity Contact'),
          type: const Value('both'),
          createdAt: Value(_dt(9)),
          updatedAt: Value(_dt(10)),
          localUpdatedAt: Value(_dt(10)),
        ),
      );
}

Future<void> _seedEntry(AppDatabase db) async {
  await db.into(db.entries).insert(
        EntriesCompanion(
          id: const Value('entry-1'),
          contactId: const Value('contact-1'),
          entryType: const Value('receivable'),
          amount: const Value(10000),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(10000),
          amountUsd: const Value(500),
          settlementType: const Value('due'),
          entryDate: Value(_dt(11)),
          status: const Value('open'),
          createdAt: Value(_dt(11)),
          updatedAt: Value(_dt(12)),
          localUpdatedAt: Value(_dt(12)),
        ),
      );
}

Future<void> _seedPayment(AppDatabase db) async {
  await db.into(db.payments).insert(
        PaymentsCompanion(
          id: const Value('payment-1'),
          contactId: const Value('contact-1'),
          paymentDirection: const Value('received'),
          amount: const Value(5000),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: const Value(5000),
          amountUsd: const Value(250),
          method: const Value('cash'),
          paymentDate: Value(_dt(13)),
          createdAt: Value(_dt(13)),
          updatedAt: Value(_dt(14)),
          localUpdatedAt: Value(_dt(14)),
        ),
      );
}

void main() {
  group('migration guard – cascade_deleted idempotency', () {
    test('column exists after fresh onCreate', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Probe by selecting the column: no throw means it exists.
      Future<bool> colExists(String table, String col) async {
        try {
          await db.customStatement('SELECT "$col" FROM "$table" LIMIT 0');
          return true;
        } catch (_) {
          return false;
        }
      }

      expect(await colExists('entries', 'cascade_deleted'), isTrue,
          reason: 'entries.cascade_deleted must exist after onCreate');
      expect(await colExists('payments', 'cascade_deleted'), isTrue,
          reason: 'payments.cascade_deleted must exist after onCreate');
    });

    test('re-adding cascade_deleted without guard throws', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Without the guard, the second ADD COLUMN would crash the migration.
      await expectLater(
        db.customStatement(
            'ALTER TABLE entries ADD COLUMN cascade_deleted INTEGER NOT NULL DEFAULT 0'),
        throwsA(anything),
      );
    });

    test('guarded path does not throw when column already exists', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Simulate the guard: check first, then conditionally add.
      Future<void> guardedAdd(String table, String col, String ddl) async {
        bool exists;
        try {
          await db.customStatement('SELECT "$col" FROM "$table" LIMIT 0');
          exists = true;
        } catch (_) {
          exists = false;
        }
        if (!exists) await db.customStatement(ddl);
      }

      // Column already exists — should not throw.
      await guardedAdd(
        'entries',
        'cascade_deleted',
        'ALTER TABLE entries ADD COLUMN cascade_deleted INTEGER NOT NULL DEFAULT 0',
      );
      await guardedAdd(
        'payments',
        'cascade_deleted',
        'ALTER TABLE payments ADD COLUMN cascade_deleted INTEGER NOT NULL DEFAULT 0',
      );
    });

    test('entries.contact_id is nullable in schema v13', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final columns = await db.customSelect('PRAGMA table_info(entries)').get();
      final contactId = columns.singleWhere(
        (row) => row.data['name'] == 'contact_id',
      );

      expect(contactId.data['notnull'], 0);
    });
  });

  group('database integrity triggers', () {
    test('reject invalid enum values and money amounts', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      await _seedContact(db);

      await expectLater(
        db.into(db.entries).insert(
              EntriesCompanion(
                id: const Value('bad-entry'),
                contactId: const Value('contact-1'),
                entryType: const Value('unknown'),
                amount: const Value(1000),
                currency: const Value('TMT'),
                rate: const Value(20),
                amountTmt: const Value(1000),
                amountUsd: const Value(50),
                settlementType: const Value('due'),
                entryDate: Value(_dt(11)),
                status: const Value('open'),
                createdAt: Value(_dt(11)),
                updatedAt: Value(_dt(12)),
                localUpdatedAt: Value(_dt(12)),
              ),
            ),
        throwsA(anything),
      );

      await expectLater(
        db.into(db.payments).insert(
              PaymentsCompanion(
                id: const Value('bad-payment'),
                contactId: const Value('contact-1'),
                paymentDirection: const Value('received'),
                amount: const Value(0),
                currency: const Value('TMT'),
                rate: const Value(20),
                amountTmt: const Value(0),
                amountUsd: const Value(0),
                method: const Value('cash'),
                paymentDate: Value(_dt(13)),
                createdAt: Value(_dt(13)),
                updatedAt: Value(_dt(14)),
                localUpdatedAt: Value(_dt(14)),
              ),
            ),
        throwsA(anything),
      );
    });

    test('null-contact entries must be cash-settled', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      Future<void> insertNullContact({
        required String id,
        required String settlementType,
      }) {
        return db.into(db.entries).insert(
              EntriesCompanion(
                id: Value(id),
                contactId: const Value(null),
                entryType: const Value('receivable'),
                amount: const Value(1000),
                currency: const Value('TMT'),
                rate: const Value(20),
                amountTmt: const Value(1000),
                amountUsd: const Value(50),
                settlementType: Value(settlementType),
                entryDate: Value(_dt(11)),
                status: const Value('closed'),
                createdAt: Value(_dt(11)),
                updatedAt: Value(_dt(12)),
                localUpdatedAt: Value(_dt(12)),
              ),
            );
      }

      await insertNullContact(id: 'walk-in', settlementType: 'cash');
      await expectLater(
        insertNullContact(id: 'orphan-debt', settlementType: 'due'),
        throwsA(anything),
      );
    });

    test('reject inconsistent credit balances and invalid settings', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      await _seedContact(db);
      await _seedEntry(db);
      await _seedPayment(db);

      await expectLater(
        db.into(db.creditBalances).insert(
              CreditBalancesCompanion(
                id: const Value('bad-credit'),
                contactId: const Value('contact-1'),
                sourcePaymentId: const Value('payment-1'),
                currency: const Value('TMT'),
                rate: const Value(20),
                originalAmount: const Value(1000),
                remainingAmount: const Value(1001),
                amountTmt: const Value(1000),
                amountUsd: const Value(50),
                creditType: const Value('overpayment'),
                status: const Value('open'),
                createdAt: Value(_dt(15)),
                updatedAt: Value(_dt(16)),
              ),
            ),
        throwsA(anything),
      );

      await expectLater(
        db.into(db.appSettings).insert(
              const AppSettingsCompanion(
                id: Value(1),
                displayCurrency: Value('TMT'),
                defaultCurrency: Value('TMT'),
                defaultRate: Value(20),
                language: Value('en'),
              ),
            ),
        throwsA(anything),
      );
    });

    test('reject invalid cash_adjustments (Kassa v8)', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      // Bad direction.
      await expectLater(
        db.into(db.cashAdjustments).insert(
              CashAdjustmentsCompanion(
                id: const Value('bad-dir'),
                direction: const Value('sideways'),
                rate: const Value(1),
                amountTmt: const Value(1000),
                amountUsd: const Value(0),
                adjustmentDate: Value(_dt(9)),
                createdAt: Value(_dt(9)),
                updatedAt: Value(_dt(9)),
              ),
            ),
        throwsA(anything),
      );

      // Negative amount.
      await expectLater(
        db.into(db.cashAdjustments).insert(
              CashAdjustmentsCompanion(
                id: const Value('bad-amt'),
                direction: const Value('in'),
                rate: const Value(1),
                amountTmt: const Value(-1),
                amountUsd: const Value(0),
                adjustmentDate: Value(_dt(9)),
                createdAt: Value(_dt(9)),
                updatedAt: Value(_dt(9)),
              ),
            ),
        throwsA(anything),
      );

      // A valid row inserts fine.
      await db.into(db.cashAdjustments).insert(
            CashAdjustmentsCompanion(
              id: const Value('good'),
              direction: const Value('in'),
              rate: const Value(1),
              amountTmt: const Value(1000),
              amountUsd: const Value(0),
              adjustmentDate: Value(_dt(9)),
              createdAt: Value(_dt(9)),
              updatedAt: Value(_dt(9)),
            ),
          );
      final rows = await db.select(db.cashAdjustments).get();
      expect(rows, hasLength(1));
    });
  });

  group('schema v9 — quick_captures', () {
    test('quick_captures table exists with correct columns', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='quick_captures'",
          )
          .get();
      expect(tables, hasLength(1), reason: 'quick_captures table must exist');

      final cols = await db
          .customSelect(
            "PRAGMA table_info('quick_captures')",
          )
          .get();
      final colNames = cols.map((r) => r.read<String>('name')).toSet();
      expect(
          colNames,
          containsAll({
            'id',
            'kind',
            'file_path',
            'duration_ms',
            'status',
            'note',
            'linked_record_id',
            'linked_record_type',
            'created_at',
            'updated_at',
            'is_deleted',
          }));
    });

    test('integrity trigger rejects bad kind', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      await expectLater(
        db.customStatement(
          "INSERT INTO quick_captures (id, kind, file_path, status, created_at, updated_at, is_deleted) "
          "VALUES ('x', 'bad', '/tmp/x', 'pending', '2026-01-01', '2026-01-01', 0)",
        ),
        throwsA(anything),
        reason: 'integrity trigger must reject kind not in (voice, photo)',
      );
    });

    test('integrity trigger rejects bad status', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      await expectLater(
        db.customStatement(
          "INSERT INTO quick_captures (id, kind, file_path, status, created_at, updated_at, is_deleted) "
          "VALUES ('x', 'voice', '/tmp/x', 'bad_status', '2026-01-01', '2026-01-01', 0)",
        ),
        throwsA(anything),
        reason: 'integrity trigger must reject status not in (pending, done)',
      );
    });

    test('integrity trigger rejects non-positive voice duration', () async {
      final db = _memoryDb();
      addTearDown(db.close);

      await expectLater(
        db.customStatement(
          "INSERT INTO quick_captures (id, kind, file_path, duration_ms, status, created_at, updated_at, is_deleted) "
          "VALUES ('x', 'voice', '/tmp/x', 0, 'pending', '2026-01-01', '2026-01-01', 0)",
        ),
        throwsA(anything),
      );

      await db.customStatement(
        "INSERT INTO quick_captures (id, kind, file_path, duration_ms, status, created_at, updated_at, is_deleted) "
        "VALUES ('ok', 'voice', '/tmp/ok', 1, 'pending', '2026-01-01', '2026-01-01', 0)",
      );
      final count = await db
          .customSelect(
            'SELECT COUNT(*) AS row_count FROM quick_captures',
          )
          .getSingle();
      expect(count.read<int>('row_count'), 1);
    });
  });

  group('migration v7 → v8 (Kassa)', () {
    test(
        'adds cash_adjustments + kassa settings without duplicate-column crash',
        () async {
      // Simulate a v7 database: build the v8 schema then drop the v8 additions,
      // so onUpgrade(from:7) must add them back exactly once.
      final raw = NativeDatabase.memory();
      final db = AppDatabase.forTesting(raw);
      addTearDown(db.close);
      // Touch the db so onCreate (v8) runs.
      await db.customStatement('SELECT 1');

      // Roll back to a v7 shape.
      await db.customStatement('DROP TABLE IF EXISTS cash_adjustments');
      await db.customStatement(
          'ALTER TABLE app_settings DROP COLUMN kassa_enabled');
      await db.customStatement(
          'ALTER TABLE app_settings DROP COLUMN opening_cash_tmt');

      // Re-run the upgrade from v7. Must not throw (guards handle re-adds).
      await db.customStatement('PRAGMA writable_schema = OFF');
      await (db.migration.onUpgrade)(
        Migrator(db),
        7,
        db.schemaVersion,
      );

      // The v8 additions are back.
      Future<bool> colExists(String table, String col) async {
        try {
          await db.customStatement('SELECT "$col" FROM "$table" LIMIT 0');
          return true;
        } catch (_) {
          return false;
        }
      }

      expect(await colExists('app_settings', 'kassa_enabled'), isTrue);
      expect(await colExists('app_settings', 'opening_cash_tmt'), isTrue);
      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='cash_adjustments'",
          )
          .get();
      expect(tables, hasLength(1));
    });
  });

  group('migration v9 → v10 (capture integrity)', () {
    test('rebuilds existing triggers with the voice-duration check', () async {
      final raw = NativeDatabase.memory();
      final db = AppDatabase.forTesting(raw);
      addTearDown(db.close);
      await db.customStatement('SELECT 1');

      for (final operation in ['insert', 'update']) {
        await db.customStatement(
          'DROP TRIGGER IF EXISTS quick_captures_integrity_$operation',
        );
        await db.customStatement('''
CREATE TRIGGER quick_captures_integrity_$operation
BEFORE ${operation.toUpperCase()} ON quick_captures
WHEN NEW.kind NOT IN ('voice', 'photo')
  OR NEW.status NOT IN ('pending', 'done')
BEGIN
  SELECT RAISE(ABORT, 'quick_captures integrity check failed');
END
''');
      }

      await (db.migration.onUpgrade)(Migrator(db), 9, 10);

      await expectLater(
        db.customStatement(
          "INSERT INTO quick_captures (id, kind, file_path, duration_ms, status, created_at, updated_at, is_deleted) "
          "VALUES ('x', 'voice', '/tmp/x', -1, 'pending', 1, 1, 0)",
        ),
        throwsA(anything),
      );
    });
  });

  group('migration v11 → v12 (non-cash payment methods)', () {
    test('rebuilds payment integrity trigger to allow goods and forgiven',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      await _seedContact(db);

      for (final operation in ['insert', 'update']) {
        await db.customStatement(
          'DROP TRIGGER IF EXISTS payments_integrity_$operation',
        );
      }
      await db.customStatement('''
CREATE TRIGGER payments_integrity_insert
BEFORE INSERT ON payments
WHEN NEW.payment_direction NOT IN ('received', 'sent')
OR NEW.amount <= 0
OR NEW.currency NOT IN ('TMT', 'USD')
OR NEW.rate <= 0
OR NEW.amount_tmt < 0
OR NEW.amount_usd < 0
OR NEW.method NOT IN ('cash', 'bank', 'mixed')
BEGIN
  SELECT RAISE(ABORT, 'payments integrity check failed');
END
''');

      await expectLater(
        db.into(db.payments).insert(
              PaymentsCompanion(
                id: const Value('goods-before-upgrade'),
                contactId: const Value('contact-1'),
                paymentDirection: const Value('received'),
                amount: const Value(30000),
                currency: const Value('TMT'),
                rate: const Value(20),
                amountTmt: const Value(30000),
                amountUsd: const Value(1500),
                method: const Value('goods'),
                paymentDate: Value(_dt(13)),
                createdAt: Value(_dt(13)),
                updatedAt: Value(_dt(14)),
                localUpdatedAt: Value(_dt(14)),
              ),
            ),
        throwsA(anything),
      );

      await (db.migration.onUpgrade)(Migrator(db), 11, db.schemaVersion);

      for (final method in ['goods', 'forgiven']) {
        await db.into(db.payments).insert(
              PaymentsCompanion(
                id: Value('$method-after-upgrade'),
                contactId: const Value('contact-1'),
                paymentDirection: const Value('received'),
                amount: const Value(30000),
                currency: const Value('TMT'),
                rate: const Value(20),
                amountTmt: const Value(30000),
                amountUsd: const Value(1500),
                method: Value(method),
                paymentDate: Value(_dt(13)),
                createdAt: Value(_dt(13)),
                updatedAt: Value(_dt(14)),
                localUpdatedAt: Value(_dt(14)),
              ),
            );
      }

      final rows = await db.select(db.payments).get();
      expect(
        rows.map((row) => row.method),
        containsAll(['goods', 'forgiven']),
      );
    });
  });

  group('schema v14 — record attachments', () {
    test('creates attachment table and enforces record/kind integrity',
        () async {
      final db = _memoryDb();
      addTearDown(db.close);
      await db.customStatement('SELECT 1');

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='record_attachments'",
          )
          .get();
      expect(tables, hasLength(1));

      final now = DateTime.now();
      await db.into(db.recordAttachments).insert(
            RecordAttachmentsCompanion.insert(
              id: 'attachment-1',
              recordType: 'entry',
              recordId: 'entry-1',
              kind: 'image',
              fileName: 'receipt.jpg',
              filePath: '/tmp/receipt.jpg',
              fileSize: 120,
              createdAt: now,
            ),
          );

      await expectLater(
        db.into(db.recordAttachments).insert(
              RecordAttachmentsCompanion.insert(
                id: 'attachment-invalid',
                recordType: 'contact',
                recordId: 'contact-1',
                kind: 'archive',
                fileName: 'bad.zip',
                filePath: '/tmp/bad.zip',
                fileSize: 1,
                createdAt: now,
              ),
            ),
        throwsA(anything),
      );
    });

    test('migration from v13 creates the attachment table and index', () async {
      final db = _memoryDb();
      addTearDown(db.close);
      await db.customStatement('SELECT 1');
      await db.customStatement('DROP TABLE record_attachments');

      await (db.migration.onUpgrade)(Migrator(db), 13, db.schemaVersion);

      final tables = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='record_attachments'",
          )
          .get();
      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_attachments_record'",
          )
          .get();
      expect(tables, hasLength(1));
      expect(indexes, hasLength(1));
    });
  });
}

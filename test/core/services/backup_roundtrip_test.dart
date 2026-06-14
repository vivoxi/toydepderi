import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/backup_service.dart';

void main() {
  test('backup export and import round-trips the current schema', () async {
    final sourceDb = AppDatabase.forTesting(NativeDatabase.memory());
    final now = DateTime.utc(2026, 6, 14, 10, 30);

    late String backupJson;
    late BackupPreview preview;
    try {
      await sourceDb.into(sourceDb.people).insert(PeopleCompanion.insert(
            id: 'person-roundtrip',
            householdId: 'hh-default',
            fullName: 'Aman Geldiyew',
            phone: const Value('+99361123456'),
            createdAt: now,
            updatedAt: now,
          ));
      await sourceDb.into(sourceDb.gifts).insert(GiftsCompanion.insert(
            id: 'gift-roundtrip',
            personId: 'person-roundtrip',
            direction: 'received',
            eventId: const Value('evt-nika'),
            cashAmount: const Value(125000),
            currency: const Value('TMT'),
            giftDate: now,
            createdAt: now,
            updatedAt: now,
          ));
      await sourceDb.into(sourceDb.giftItems).insert(GiftItemsCompanion.insert(
            id: 'gift-item-haly',
            giftId: 'gift-roundtrip',
            itemType: 'haly',
            createdAt: now,
          ));
      await sourceDb.into(sourceDb.giftItems).insert(GiftItemsCompanion.insert(
            id: 'gift-item-altyn',
            giftId: 'gift-roundtrip',
            itemType: 'altyn',
            quantity: const Value(2),
            createdAt: now,
          ));
      await sourceDb.into(sourceDb.expenses).insert(ExpensesCompanion.insert(
            id: 'expense-roundtrip',
            categoryId: 'cat-toy-mekany',
            eventId: const Value('evt-nika'),
            amount: 350000,
            currency: const Value('TMT'),
            spentDate: now,
            createdAt: now,
            updatedAt: now,
          ));
      await sourceDb.into(sourceDb.loans).insert(LoansCompanion.insert(
            id: 'loan-roundtrip',
            toyId: const Value('toy-default'),
            personId: 'person-roundtrip',
            amount: 1000000,
            currency: const Value('USD'),
            dateTaken: now,
            createdAt: now,
            updatedAt: now,
          ));
      await sourceDb
          .into(sourceDb.loanPayments)
          .insert(LoanPaymentsCompanion.insert(
            id: 'loan-payment-roundtrip',
            loanId: 'loan-roundtrip',
            amount: 250000,
            paidDate: now,
            createdAt: now,
          ));
      await (sourceDb.update(sourceDb.toys)
            ..where((t) => t.id.equals('toy-default')))
          .write(const ToysCompanion(celebrationKind: Value('sunnet')));

      final sourceService = BackupService(sourceDb, appVersion: 'test');
      backupJson = await sourceService.buildJsonString();
      preview = sourceService.previewFromJson(backupJson);
    } finally {
      await sourceDb.close();
    }

    expect(preview.people, 1);
    expect(preview.gifts, 1);
    expect(preview.expenses, 1);
    expect(preview.loans, 1);

    final importedDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(importedDb.close);
    final importedService = BackupService(importedDb, appVersion: 'test');
    await importedService.importJson(backupJson);

    final person = (await importedDb.select(importedDb.people).get()).single;
    expect(person.id, 'person-roundtrip');
    expect(person.fullName, 'Aman Geldiyew');

    final gift = (await importedDb.select(importedDb.gifts).get()).single;
    expect(gift.id, 'gift-roundtrip');
    expect(gift.direction, 'received');
    expect(gift.cashAmount, 125000);

    final giftItems = await importedDb.select(importedDb.giftItems).get();
    expect(giftItems, hasLength(2));
    expect(
      giftItems.map((item) => item.itemType),
      containsAll(<String>['haly', 'altyn']),
    );

    final expense = (await importedDb.select(importedDb.expenses).get()).single;
    expect(expense.id, 'expense-roundtrip');
    expect(expense.categoryId, 'cat-toy-mekany');
    expect(expense.amount, 350000);

    final loan = (await importedDb.select(importedDb.loans).get()).single;
    expect(loan.id, 'loan-roundtrip');
    expect(loan.amount, 1000000);
    expect(loan.currency, 'USD');

    final payment =
        (await importedDb.select(importedDb.loanPayments).get()).single;
    expect(payment.id, 'loan-payment-roundtrip');
    expect(payment.loanId, 'loan-roundtrip');
    expect(payment.amount, 250000);

    final restoredToy = (await (importedDb.select(importedDb.toys)
              ..where((t) => t.id.equals('toy-default')))
            .get())
        .single;
    expect(restoredToy.celebrationKind, 'sunnet');

    final tamperedChecksum = jsonDecode(backupJson) as Map<String, dynamic>;
    tamperedChecksum['checksum_sha256'] = 'tampered';
    expect(
      () => importedService.previewFromJson(jsonEncode(tamperedChecksum)),
      throwsA(isA<BackupParseException>()),
    );

    final bumpedVersion = jsonDecode(backupJson) as Map<String, dynamic>;
    bumpedVersion['schema_version'] = BackupService.kBackupSchemaVersion + 1;
    expect(
      () => importedService.previewFromJson(jsonEncode(bumpedVersion)),
      throwsA(isA<BackupVersionException>()),
    );
  });
}

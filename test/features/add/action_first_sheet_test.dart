import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/add/action_first_sheet.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';
import 'package:toy_depderi/features/entries/data/entry_mapper.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';
import 'package:mocktail/mocktail.dart';

class _FakeSettingsRepo extends Mock implements SettingsRepository {}

Contact _contact() => Contact(
      id: 'c1',
      name: 'Aman',
      type: ContactType.both,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
    );

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _insertContact(AppDatabase db, String id, DateTime now) {
  return db.into(db.contacts).insert(
        ContactsCompanion(
          id: Value(id),
          name: const Value('Aman'),
          type: const Value('both'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
}

Future<void> _insertEntry(
  AppDatabase db, {
  required String id,
  required String contactId,
  required String entryType,
  required int amount,
  required DateTime now,
}) {
  return db.into(db.entries).insert(
        EntriesCompanion(
          id: Value(id),
          contactId: Value(contactId),
          entryType: Value(entryType),
          amount: Value(amount),
          currency: const Value('TMT'),
          rate: const Value(20),
          amountTmt: Value(amount),
          amountUsd: Value((amount / 20).round()),
          settlementType: const Value('due'),
          entryDate: Value(now),
          status: const Value('open'),
          createdAt: Value(now),
          updatedAt: Value(now),
          localUpdatedAt: Value(now),
        ),
      );
}

void _setTall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

List<Override> _dbOverrides(
  AppDatabase db,
  DateTime now, {
  List<Contact> contacts = const [],
}) =>
    [
      appDatabaseProvider.overrideWithValue(db),
      entitlementProvider.overrideWithValue(
        Entitlement(
            plan: Plan.pro, expiresAt: now.add(const Duration(days: 30))),
      ),
      allContactsWatchProvider.overrideWith((ref) => Stream.value(contacts)),
      favoriteContactsProvider.overrideWithValue(const <Contact>[]),
    ];

Future<void> _pumpAwhile(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

/// The full preview text shown in the sheet (net line + kassa line).
String _previewData(WidgetTester tester) {
  final texts = tester.widgetList<Text>(find.byType(Text));
  return texts.map((t) => t.data ?? '').firstWhere(
      (d) => d.contains('→') || d.contains('Касса'),
      orElse: () => '');
}

/// Drives the action-first sheet against a real in-memory database, with the
/// ordered teardown drift needs (pump → dispose container → pump → close db →
/// pump) so no stream-query timer is left pending after the tree is disposed.
Future<void> _runSheet(
  WidgetTester tester, {
  required AppDatabase db,
  required List<Override> overrides,
  Contact? contact,
  ActionFirstOperation? initialOperation,
  ContactActionShortcut? contactShortcut,
  required Future<void> Function() body,
}) async {
  final container = ProviderContainer(overrides: overrides);
  try {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => showActionFirstSheet(
                    context,
                    ref,
                    contact: contact,
                    initialOperation: initialOperation,
                    contactShortcut: contactShortcut,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await body();
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
    await tester.pump(Duration.zero);
    await db.close();
    await tester.pump(Duration.zero);
  }
}

/// Lightweight host (no database) for the action/person steps.
Widget _plainHost({List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Consumer(
        builder: (context, ref, _) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => showActionFirstSheet(context, ref),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  final l = lookupAppLocalizations(const Locale('ru'));
  final tk = lookupAppLocalizations(const Locale('tk'));

  group('contact-first flow', () {
    test('Turkmen operation labels use the agreed wording', () {
      expect(tk.operationCreditSale, 'Karzyna haryt satdym');
      expect(tk.operationCreditPurchase, 'Karzyna haryt aldym');
      expect(tk.operationCashGoodsSale, 'Nagt haryt satdym');
      expect(tk.operationCashGoodsPurchase, 'Nagt haryt aldym');
      expect(tk.operationLoanGiven, 'Karz pul berdim');
      expect(tk.operationLoanReceived, 'Karz pul aldym');
      expect(tk.operationReceivablePayment, 'Algymdan töleg aldym');
      expect(tk.operationPayablePayment, 'Bergimden töledim');
    });

    testWidgets(
        'first step asks whether a contact exists and shows note actions',
        (tester) async {
      _setTall(tester);
      await tester.pumpWidget(_plainHost());
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text(l.actionContactPresent), findsOneWidget);
      expect(find.text(l.actionContactPresentSubtitle), findsOneWidget);
      expect(find.text(l.actionContactAbsent), findsOneWidget);
      expect(find.text(l.actionContactAbsentSubtitle), findsOneWidget);
      expect(find.text(l.voiceNoteTile), findsOneWidget);
      expect(find.text(l.textNoteTile), findsOneWidget);
    });

    testWidgets('contact path selects a person before showing operations',
        (tester) async {
      _setTall(tester);
      await tester.pumpWidget(
        _plainHost(
          overrides: [
            allContactsWatchProvider
                .overrideWith((ref) => Stream.value([_contact()])),
            favoriteContactsProvider.overrideWithValue(const <Contact>[]),
            contactTotalReceivableProvider.overrideWith((ref, id) => 10000),
            contactTotalPayableProvider.overrideWith((ref, id) => 5000),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l.actionContactPresent));
      await tester.pumpAndSettle();

      expect(find.text(l.actionWhoTitle), findsOneWidget);
      expect(find.text('Aman'), findsOneWidget);

      await tester.tap(find.text('Aman'));
      await tester.pumpAndSettle();

      expect(find.text(l.operationCreditSale), findsOneWidget);
      expect(find.text(l.operationCreditPurchase), findsOneWidget);
      expect(find.text(l.operationCashGoodsSale), findsOneWidget);
      expect(find.text(l.operationCashGoodsPurchase), findsOneWidget);
      expect(find.text(l.operationLoanGiven), findsOneWidget);
      expect(find.text(l.operationLoanReceived), findsOneWidget);
      expect(find.text(l.operationReceivablePayment), findsOneWidget);
      expect(find.text(l.operationPayablePayment), findsOneWidget);
    });

    testWidgets('no-contact path shows goods, expense, and cash operations',
        (tester) async {
      _setTall(tester);
      await tester.pumpWidget(_plainHost());
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l.actionContactAbsent));
      await tester.pumpAndSettle();

      expect(find.text(l.operationCashGoodsSale), findsOneWidget);
      expect(find.text(l.operationCashGoodsPurchase), findsOneWidget);
      expect(find.text(l.intentExpense), findsOneWidget);
      expect(find.text(l.operationCashDeposit), findsOneWidget);
      expect(find.text(l.operationCashWithdrawal), findsOneWidget);
      expect(find.text(l.operationCashSale), findsNothing);
      expect(find.text(l.operationCashPurchase), findsNothing);
      expect(find.text(l.operationCreditSale), findsNothing);
      expect(find.text(l.operationReceivablePayment), findsNothing);
    });

    testWidgets(
        'money-in shortcut skips the single-tile menu when no receivable exists',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        contactShortcut: ContactActionShortcut.moneyIn,
        overrides: [
          ..._dbOverrides(db, now),
          contactTotalReceivableProvider.overrideWith((ref, id) => 0),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          // Only the cash-sale operation is possible, so the lone-tile menu is
          // skipped and we land straight on the amount step.
          expect(find.byKey(const Key('action-first-amount')), findsOneWidget);
          expect(find.text(l.operationCashGoodsSale), findsNothing);
          expect(find.text(l.operationReceivablePayment), findsNothing);
        },
      );
    });

    testWidgets(
        'money-in shortcut keeps the menu when a receivable can be settled',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        contactShortcut: ContactActionShortcut.moneyIn,
        overrides: [
          ..._dbOverrides(db, now),
          contactTotalReceivableProvider.overrideWith((ref, id) => 30000),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          // Two operations → the menu stays; no auto-skip to the amount step.
          expect(find.text(l.operationCashGoodsSale), findsOneWidget);
          expect(find.text(l.operationReceivablePayment), findsOneWidget);
          expect(find.byKey(const Key('action-first-amount')), findsNothing);
        },
      );
    });
  });

  group('preview (Fix 1) — directional words, no signs', () {
    testWidgets('same side shortens to one direction phrase, no +/− signs',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
        ),
        overrides: [
          ..._dbOverrides(db, DateTime.now()),
          // They owe me 300.00.
          contactTotalReceivableProvider.overrideWith((ref, id) => 30000),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);

          final netLine = _previewData(tester).split('\n').first;
          expect(netLine, contains('Мне должны'));
          expect(netLine, contains('→'));
          expect(netLine, isNot(contains('+')));
          expect(netLine, isNot(contains('−')));
        },
      );
    });

    testWidgets('crossing zero phrases each side independently, no signs',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
        ),
        overrides: [
          ..._dbOverrides(db, DateTime.now()),
          // They owe me 100.00.
          contactTotalReceivableProvider.overrideWith((ref, id) => 10000),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          // Pay 300 against a 100 debt → flips to "I owe them 200".
          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '300');
          await _pumpAwhile(tester);

          final netLine = _previewData(tester).split('\n').first;
          expect(netLine, contains('Мне должны'));
          expect(netLine, contains('Я должен'));
          expect(netLine, isNot(contains('+')));
          expect(netLine, isNot(contains('−')));
        },
      );
    });
  });

  group('preview (Fix 3) — currency mixing', () {
    testWidgets('net line in display currency, kassa line in TMT',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final repo = _FakeSettingsRepo();
      when(() => repo.getSettings()).thenAnswer((_) async =>
          const AppSettingsModel(
              displayCurrency: 'USD', defaultCurrency: 'TMT', defaultRate: 20));
      when(() => repo.watchSettings())
          .thenAnswer((_) => const Stream<AppSettingsModel>.empty());

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
        ),
        overrides: [
          ..._dbOverrides(db, DateTime.now()),
          settingsDaoProvider.overrideWithValue(repo),
          // Balances are stored in display currency (USD): they owe me 10.00.
          contactTotalReceivableProvider.overrideWith((ref, id) => 1000),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.pumpAndSettle();
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          // 100 TMT entered → 5.00 USD on the balance, 100.00 TMT in the kassa.
          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);

          final preview = _previewData(tester);
          final netLine = preview.split('\n').first;
          expect(netLine, contains('USD'));
          expect(netLine, isNot(contains('TMT')));
          expect(preview, contains(l.intentDebtPayment));
          expect(preview, contains(l.kassaMoneyIncreases));
          expect(preview, contains('TMT'));
        },
      );
    });

    testWidgets('money out debt payment describes debt and cash outcomes',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.debtPayment,
        ),
        overrides: [
          ..._dbOverrides(db, DateTime.now()),
          contactTotalReceivableProvider.overrideWith((ref, id) => 0),
          contactTotalPayableProvider.overrideWith((ref, id) => 15000),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);

          final preview = _previewData(tester);
          expect(preview, contains(l.intentDebtPayment));
          expect(preview, contains(l.kassaMoneyDecreases));
        },
      );
    });

    testWidgets('goods paid now says debt unchanged and cash changes',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.paidNow,
        ),
        overrides: [
          ..._dbOverrides(db, DateTime.now()),
          contactTotalReceivableProvider.overrideWith((ref, id) => 0),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);

          final preview = _previewData(tester);
          expect(preview, contains(l.intentPaidNow));
          expect(preview, contains(l.kassaMoneyIncreases));
        },
      );
    });
  });

  group('save dispatch', () {
    testWidgets('global contact flow saves Karzyna satdym as a due receivable',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);

      await _runSheet(
        tester,
        db: db,
        overrides: _dbOverrides(db, now, contacts: [_contact()]),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.actionContactPresent));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Aman'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.operationCreditSale));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final entries = await db.select(db.entries).get();
          expect(entries, hasLength(1));
          expect(entries.single.contactId, 'c1');
          expect(entries.single.entryType, 'receivable');
          expect(entries.single.settlementType, 'due');
          expect(entries.single.status, 'open');
        },
      );
    });

    testWidgets('moneyOut + newDebt persists a receivable dueCash entry',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.newDebt,
        ),
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final entries = await db.select(db.entries).get();
          expect(entries, hasLength(1));
          expect(entries.single.contactId, 'c1');
          expect(entries.single.entryType, 'receivable');
          expect(entries.single.settlementType, 'dueCash');
          expect(entries.single.status, 'open');
        },
      );
    });

    testWidgets('goodsOut + newDebt persists a receivable due entry',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.newDebt,
        ),
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final entries = await db.select(db.entries).get();
          expect(entries, hasLength(1));
          expect(entries.single.entryType, 'receivable');
          expect(entries.single.settlementType, 'due');
          expect(entries.single.status, 'open');
        },
      );
    });

    testWidgets('goodsOut + paidNow persists a closed cash entry',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.paidNow,
        ),
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final entries = await db.select(db.entries).get();
          expect(entries, hasLength(1));
          expect(entries.single.entryType, 'receivable');
          expect(entries.single.settlementType, 'cash');
          // A cash sale is settled on the spot, so the ledger recompute closes
          // it — it must not linger as an outstanding receivable.
          expect(entries.single.status, 'closed');
        },
      );
    });

    testWidgets('moneyIn + debtPayment records a received cash payment',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);
      await _insertEntry(db,
          id: 'e1',
          contactId: 'c1',
          entryType: 'receivable',
          amount: 50000,
          now: now);

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
        ),
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 16);

          final payments = await db.select(db.payments).get();
          expect(payments, hasLength(1));
          expect(payments.single.contactId, 'c1');
          expect(payments.single.paymentDirection, 'received');
          expect(payments.single.method, 'cash');
        },
      );
    });

    testWidgets(
        'repayment spans old debts automatically and leaves one running balance',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);
      await _insertEntry(
        db,
        id: 'old-100',
        contactId: 'c1',
        entryType: 'payable',
        amount: 10000,
        now: now.subtract(const Duration(days: 1)),
      );
      await _insertEntry(
        db,
        id: 'new-150',
        contactId: 'c1',
        entryType: 'payable',
        amount: 15000,
        now: now,
      );

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyOut,
          intent: IntentKind.debtPayment,
        ),
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '200');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 16);

          final payments = await db.select(db.payments).get();
          final entries = await db.select(db.entries).get();
          final allocations = await db.select(db.paymentAllocations).get();
          final outstanding = resolveOutstandingEntriesFromRows(
            entries: entries.map(entryRowToEntry).toList(),
            allocationRows: allocations,
          );

          expect(payments, hasLength(1));
          expect(payments.single.paymentDirection, 'sent');
          expect(allocations, hasLength(2));
          expect(outstanding, hasLength(1));
          expect(outstanding.single.id, 'new-150');
          expect(outstanding.single.amountTmt, 5000);
        },
      );
    });

    testWidgets('goodsOut + debtPayment records a sent goods payment',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();
      await _insertContact(db, 'c1', now);
      // I owe them ⇒ an open payable to settle with goods.
      await _insertEntry(db,
          id: 'e1',
          contactId: 'c1',
          entryType: 'payable',
          amount: 50000,
          now: now);

      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.goodsOut,
          intent: IntentKind.debtPayment,
        ),
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 16);

          final payments = await db.select(db.payments).get();
          expect(payments, hasLength(1));
          expect(payments.single.paymentDirection, 'sent');
          expect(payments.single.method, 'goods');
        },
      );
    });

    testWidgets('no-person goodsOut persists a null-contact closed cash entry',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();

      await _runSheet(
        tester,
        db: db,
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.actionContactAbsent));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.operationCashGoodsSale));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final entries = await db.select(db.entries).get();
          expect(entries, hasLength(1));
          expect(entries.single.contactId, isNull);
          expect(entries.single.entryType, 'receivable');
          expect(entries.single.settlementType, 'cash');
          expect(entries.single.status, 'closed');
        },
      );
    });

    testWidgets('no-person cash withdrawal persists a cash adjustment out',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();

      await _runSheet(
        tester,
        db: db,
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.actionContactAbsent));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.operationCashWithdrawal));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final adjustments = await db.select(db.cashAdjustments).get();
          expect(adjustments, hasLength(1));
          expect(adjustments.single.direction, 'out');
        },
      );
    });

    testWidgets('no-person expense persists a categorized cash expense',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();

      await _runSheet(
        tester,
        db: db,
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.actionContactAbsent));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.intentExpense));
          await tester.pumpAndSettle();

          expect(find.text(l.expenseCategoryOther), findsOneWidget);
          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final expenses = await db.select(db.expenses).get();
          expect(expenses, hasLength(1));
          expect(expenses.single.categoryId, 'cat-other');
          expect(expenses.single.amountTmt, 10000);
          expect(expenses.single.paidFromCash, isTrue);
        },
      );
    });

    testWidgets('no-person moneyIn persists a cash adjustment in',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      final now = DateTime.now();

      await _runSheet(
        tester,
        db: db,
        overrides: _dbOverrides(db, now),
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.actionContactAbsent));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.operationCashDeposit));
          await tester.pumpAndSettle();

          await tester.enterText(
              find.byKey(const Key('action-first-amount')), '100');
          await _pumpAwhile(tester);
          await tester.tap(find.text(l.save));
          await _pumpAwhile(tester, 12);

          final adjustments = await db.select(db.cashAdjustments).get();
          expect(adjustments, hasLength(1));
          expect(adjustments.single.direction, 'in');
        },
      );
    });
  });

  group('context breadcrumb (review #1 — keep who · what visible)', () {
    testWidgets('amount step shows "contact · operation" under the title',
        (tester) async {
      _setTall(tester);
      final db = _memoryDb();
      await _runSheet(
        tester,
        db: db,
        contact: _contact(),
        initialOperation: const ActionFirstOperation(
          action: LedgerActionKind.moneyIn,
          intent: IntentKind.debtPayment,
        ),
        overrides: [
          ..._dbOverrides(db, DateTime.now()),
          contactTotalReceivableProvider.overrideWith((ref, id) => 30000),
          contactTotalPayableProvider.overrideWith((ref, id) => 0),
        ],
        body: () async {
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();

          // The sheet opens straight on the amount step (contact + operation
          // prefilled); the breadcrumb must name both so the operation can't be
          // misread as a bare "amount" screen.
          expect(
            find.text('Aman · ${l.operationReceivablePayment}'),
            findsOneWidget,
          );
        },
      );
    });
  });
}

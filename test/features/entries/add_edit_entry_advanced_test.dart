import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/localization/app_localizations_ru.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/presentation/add_edit_entry_screen.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:mocktail/mocktail.dart';

class _FakeSettingsRepo extends Mock implements SettingsRepository {}

void main() {
  // Russian: Material/Cupertino localization delegates support it (Turkmen is
  // not in GlobalMaterialLocalizations, which TextField requires under test).
  final l = AppLocalizationsRu();

  Widget harness() {
    final repo = _FakeSettingsRepo();
    when(() => repo.getSettings())
        .thenAnswer((_) async => const AppSettingsModel());
    when(() => repo.watchSettings())
        .thenAnswer((_) => const Stream<AppSettingsModel>.empty());

    return ProviderScope(
      overrides: [
        settingsDaoProvider.overrideWithValue(repo),
        allContactsProvider
            .overrideWith((ref) => Stream.value(const <Contact>[])),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ru'),
        home: AddEditEntryScreen(),
      ),
    );
  }

  group('AddEditEntryScreen advanced expander', () {
    testWidgets('settlement is a visible question; advanced reveals rate on tap',
        (tester) async {
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      // The settlement question is now a plain, always-visible control.
      expect(find.text(l.settlementQuestion.toUpperCase()), findsOneWidget);
      expect(find.text(l.settlementLater), findsOneWidget);
      expect(find.text(l.settlementNow), findsOneWidget);

      // The "Advanced" toggle is always visible.
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);

      // The exchange-rate row (an advanced field) is hidden initially.
      expect(find.textContaining(l.rate), findsNothing);

      // Tapping the toggle reveals the advanced fields.
      await tester.ensureVisible(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune_rounded), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.textContaining(l.rate), findsOneWidget);
    });

    testWidgets('save with only contact and amount uses plain defaults',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now();
      await db.into(db.contacts).insert(
            ContactsCompanion(
              id: const Value('contact-1'),
              name: const Value('Aman'),
              type: const Value('both'),
              createdAt: Value(now),
              updatedAt: Value(now),
              localUpdatedAt: Value(now),
            ),
          );
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          entitlementProvider.overrideWithValue(
            Entitlement(
              plan: Plan.pro,
              expiresAt: now.add(const Duration(days: 30)),
            ),
          ),
        ],
      );

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('ru'),
              home: AddEditEntryScreen(
                preselectedContactId: 'contact-1',
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.enterText(find.byType(TextFormField).first, '500');
        await tester.ensureVisible(find.text(l.save));
        await tester.tap(find.text(l.save));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if ((await db.select(db.entries).get()).isNotEmpty) break;
        }

        final entries = await db.select(db.entries).get();
        expect(entries, hasLength(1));
        expect(entries.single.currency, 'TMT');
        expect(entries.single.settlementType, 'due');
        expect(entries.single.dueDate, equals(null));
        expect(entries.single.entryDate.year, now.year);
        expect(entries.single.entryDate.month, now.month);
        expect(entries.single.entryDate.day, now.day);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        container.dispose();
        await tester.pump(Duration.zero);
        await db.close();
        await tester.pump(Duration.zero);
      }
    });
  });
}

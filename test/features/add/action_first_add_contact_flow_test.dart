import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/add/action_first_sheet.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/presentation/add_edit_contact_screen.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';

// Integration test for the action-first add flow's "create a contact mid-flow"
// path. It exercises the *real* production widgets — `showActionFirstSheet` and
// `AddEditContactScreen` — under a GoRouter-hosted Navigator, since the bug
// being guarded against is purely navigational (the sheet used to be dropped
// when creating a contact).
//
// A minimal GoRouter is used rather than the full `appRouterProvider`: the real
// router gates every route behind auth/onboarding redirects and wraps them in
// the nav shell + dashboard, none of which this flow depends on. The sheet
// pushes the contact form imperatively onto the same Navigator (exactly as in
// production — a go_router page push would drop the pageless bottom sheet), so
// the harness only needs the host route that opens the sheet.

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

GoRouter _router() => GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Consumer(
                builder: (context, ref, _) => FilledButton(
                  onPressed: () => showActionFirstSheet(context, ref),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ],
    );

void main() {
  final l = lookupAppLocalizations(const Locale('ru'));

  testWidgets(
      'creating a contact mid add-flow returns to the sheet and continues',
      (tester) async {
    // Tall surface so the multi-step sheet lays out without overflow.
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _memoryDb();
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        // Pro so the new-contact free-tier gate never intercepts the save.
        entitlementProvider.overrideWithValue(
          Entitlement(
              plan: Plan.pro, expiresAt: now.add(const Duration(days: 30))),
        ),
        favoriteContactsProvider.overrideWithValue(const <Contact>[]),
        contactTotalReceivableProvider.overrideWith((ref, id) => 0),
        contactTotalPayableProvider.overrideWith((ref, id) => 0),
      ],
    );

    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: _router(),
          ),
        ),
      );

      // 1. Open the action-first sheet.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // 2. Choose the "with a contact" audience → person step.
      await tester.tap(find.text(l.actionContactPresent));
      await tester.pumpAndSettle();
      expect(find.text(l.addContact), findsOneWidget);

      // 3. Tap "Add contact": the contact form is pushed OVER the sheet.
      await tester.tap(find.text(l.addContact));
      await tester.pumpAndSettle();
      expect(find.byType(AddEditContactScreen), findsOneWidget);

      // 4. Enter the new contact's name.
      await tester.enterText(
        find
            .descendant(
              of: find.byType(AddEditContactScreen),
              matching: find.byType(TextFormField),
            )
            .first,
        'Kerim',
      );
      await tester.pump();

      // 5. Save.
      await tester.tap(
        find.descendant(
          of: find.byType(AddEditContactScreen),
          matching: find.byType(ElevatedButton),
        ),
      );
      await tester.pumpAndSettle();

      // 6. The contact form is gone…
      expect(find.byType(AddEditContactScreen), findsNothing);

      // 7 + 8. …and we are back on the *still-alive* sheet, advanced to the
      //    operation step — which only renders once a contact is chosen, so its
      //    presence proves both that the sheet survived (we didn't drop to the
      //    dashboard) and that the new contact is selected. The "who" breadcrumb
      //    naming the contact confirms the selection explicitly.
      expect(find.text(l.actionIntentTitle), findsOneWidget);
      expect(find.text(l.operationCreditSale), findsOneWidget);
      expect(find.textContaining('Kerim'), findsWidgets);

      // 9. Pick an operation → amount step breadcrumb shows "who · what".
      await tester.tap(find.text(l.operationCreditSale));
      await tester.pumpAndSettle();
      expect(
        find.text('Kerim · ${l.operationCreditSale}'),
        findsOneWidget,
      );
    } finally {
      // Drift-friendly teardown: detach the tree, dispose providers, then close
      // the db so no stream-query timer outlives the test.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
    }
  });
}

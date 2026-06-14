import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/inbox/presentation/text_note_sheet.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

GoRouter _router() => GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Consumer(
              builder: (context, ref, __) => ElevatedButton(
                onPressed: () => showTextNoteSheet(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(path: '/app/inbox', builder: (_, __) => const Scaffold(body: Text('inbox'))),
      ],
    );

Widget _host(AppDatabase db) => ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router(),
      ),
    );

void main() {
  group('TextNoteSheet', () {
    testWidgets('saving a text note inserts a text capture and shows the toast', (tester) async {
      final db = _memoryDb();
      addTearDown(db.close);
      final l = lookupAppLocalizations(const Locale('ru'));
      await tester.pumpWidget(_host(db));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'un 50 manat');
      await tester.pump(); // rebuild so onChanged enables the Save button
      await tester.tap(find.text(l.captureSaveNote));
      // _save() awaits a real Drift write, which the fake-async test zone freezes.
      // Drain the real event loop so the upsert commits and _save's continuation
      // (pop + showSnackBar) is queued; then pump frames to run it and animate
      // the snackbar in. Do NOT use pumpAndSettle (snackbar auto-dismiss timer
      // never settles).
      await tester
          .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();                                  // run _save continuation (pop)
      await tester.pump(const Duration(milliseconds: 300)); // snackbar slide-in
      // Read the row with a one-shot query inside runAsync: a bare
      // `await driftStream.first` deadlocks in the fake-async test zone because the
      // stream's first emission needs a real event-loop turn.
      final rows =
          await tester.runAsync(() => db.select(db.quickCaptures).get());
      expect(rows, isNotNull);
      expect(rows!, hasLength(1));
      expect(rows.single.kind, 'text');
      expect(rows.single.note, 'un 50 manat');
      expect(find.text(l.noteSavedToast), findsOneWidget);
      // Fire the snackbar's auto-dismiss timer so no timer is pending at test end.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('save is disabled while the field is empty', (tester) async {
      final db = _memoryDb();
      addTearDown(db.close);
      final l = lookupAppLocalizations(const Locale('ru'));
      await tester.pumpWidget(_host(db));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final btn = tester.widget<FilledButton>(find.widgetWithText(FilledButton, l.captureSaveNote));
      expect(btn.onPressed, isNull);
    });
  });
}

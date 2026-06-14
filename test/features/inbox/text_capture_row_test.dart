import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_screen.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Widget _wrap(Widget child, AppDatabase db) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
    child: MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  group('TextCaptureRow', () {
    testWidgets('renders text capture with note icon, no file warning, and enabled button',
        (WidgetTester tester) async {
      final db = _memoryDb();
      try {
        // Insert a text capture
        await db.into(db.quickCaptures).insert(
              QuickCapturesCompanion.insert(
                id: 'text-capture-1',
                kind: 'text',
                filePath: '',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                note: const Value('Aman 500 aldy'),
                status: const Value('pending'),
              ),
            );

        final l = lookupAppLocalizations(const Locale('ru'));

        await tester.pumpWidget(
          _wrap(const InboxScreen(), db),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Assert: text note is visible
        expect(find.text('Aman 500 aldy'), findsOneWidget);

        // Assert: sticky note icon is shown
        expect(find.byIcon(Icons.sticky_note_2_outlined), findsOneWidget);

        // Assert: no cloud_off warning icon
        expect(find.byIcon(Icons.cloud_off), findsNothing);

        // Assert: create entry button is enabled
        final btn = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, l.inboxCreateEntry),
        );
        expect(btn.onPressed != null, true);
      } finally {
        await db.close();
      }
    });
  });
}

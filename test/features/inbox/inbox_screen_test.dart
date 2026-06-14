import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_screen.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_screen.dart';

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Widget _wrap(Widget child, AppDatabase db) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
    ],
    child: MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

Widget _wrapRouter(GoRouter router, ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets('InboxScreen shows empty state when no captures', (tester) async {
    final db = _memoryDb();
    try {
      await tester.pumpWidget(_wrap(const InboxScreen(), db));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(lookupAppLocalizations(const Locale('ru')).inboxEmpty),
        findsOneWidget,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pump(Duration.zero);
      await db.close();
    }
  });

  testWidgets('add button offers voice and text notes', (tester) async {
    final db = _memoryDb();
    final l = lookupAppLocalizations(const Locale('ru'));
    try {
      await tester.pumpWidget(_wrap(const InboxScreen(), db));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text(l.voiceNoteTile), findsOneWidget);
      expect(find.text(l.textNoteTile), findsOneWidget);

      await tester.tap(find.text(l.textNoteTile));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(l.captureSaveNote), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pump(Duration.zero);
      await db.close();
    }
  });

  testWidgets('InboxScreen shows pending voice capture row', (tester) async {
    final db = _memoryDb();
    try {
      final now = DateTime.utc(2026, 1, 1, 10);
      await db.into(db.quickCaptures).insert(QuickCapturesCompanion.insert(
            id: 'cap-1',
            kind: 'voice',
            filePath: '/a.m4a',
            durationMs: const Value(12000),
            createdAt: now,
            updatedAt: now,
          ));

      await tester.pumpWidget(_wrap(const InboxScreen(), db));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byIcon(Icons.mic), findsWidgets);
      expect(
        find.text(
          lookupAppLocalizations(const Locale('ru')).autoInsertNotConfigured,
        ),
        findsWidgets,
      );
      expect(
        find.text(
          lookupAppLocalizations(const Locale('ru')).inboxCreateEntry,
        ),
        findsOneWidget,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pump(Duration.zero);
      await db.close();
    }
  });

  testWidgets('photo capture row renders its thumbnail', (tester) async {
    final db = _memoryDb();
    final dir = Directory.systemTemp.createTempSync('inbox_photo_test_');
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    try {
      final photo = File('${dir.path}/receipt.jpg');
      photo.writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=',
        ),
      );
      final now = DateTime.utc(2026, 1, 1, 10);
      await db.into(db.quickCaptures).insert(QuickCapturesCompanion.insert(
            id: 'photo-1',
            kind: 'photo',
            filePath: photo.path,
            createdAt: now,
            updatedAt: now,
          ));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InboxScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.image), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    }
  });

  testWidgets('Create entry chooser forwards the capture id', (tester) async {
    final db = _memoryDb();
    final dir = Directory.systemTemp.createTempSync('inbox_route_test_');
    final audio = File('${dir.path}/capture.m4a')..writeAsBytesSync([1, 2, 3]);
    final l = lookupAppLocalizations(const Locale('ru'));
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    final router = GoRouter(
      initialLocation: '/app/inbox',
      routes: [
        GoRoute(
          path: '/app/inbox',
          builder: (_, __) => const InboxScreen(),
        ),
        GoRoute(
          path: '/app/entries/new',
          builder: (_, state) => Scaffold(
            body: Text('entry:${state.uri.queryParameters['captureId']}'),
          ),
        ),
      ],
    );
    try {
      final now = DateTime.utc(2026, 1, 1, 10);
      await db.into(db.quickCaptures).insert(QuickCapturesCompanion.insert(
            id: 'cap-route',
            kind: 'voice',
            filePath: audio.path,
            createdAt: now,
            updatedAt: now,
          ));

      await tester.pumpWidget(_wrapRouter(router, container));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text(l.inboxCreateEntry));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.addEntry));
      await tester.pumpAndSettle();

      expect(find.text('entry:cap-route'), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      router.dispose();
      container.dispose();
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    }
  });

  testWidgets('dashboard shows the real pending-capture nudge', (tester) async {
    final db = _memoryDb();
    final l = lookupAppLocalizations(const Locale('ru'));
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        entitlementProvider.overrideWithValue(
          const Entitlement(plan: Plan.free),
        ),
      ],
    );
    try {
      final now = DateTime.utc(2026, 1, 1, 10);
      await db.into(db.quickCaptures).insert(QuickCapturesCompanion.insert(
            id: 'cap-1',
            kind: 'voice',
            filePath: '/a.m4a',
            createdAt: now,
            updatedAt: now,
          ));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        find.text(l.inboxDashboardNudge(1)),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text(l.inboxDashboardNudge(1)), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
    }
  });

  testWidgets('Free user gets the upgrade sheet from Auto Insert',
      (tester) async {
    final db = _memoryDb();
    final dir = Directory.systemTemp.createTempSync('inbox_gate_test_');
    final audio = File('${dir.path}/capture.m4a')..writeAsBytesSync([1, 2, 3]);
    final l = lookupAppLocalizations(const Locale('ru'));
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        entitlementProvider.overrideWithValue(
          const Entitlement(plan: Plan.free),
        ),
        runtimeConfigProvider.overrideWithValue(
          const RuntimeConfig(
            distributionChannel: DistributionChannel.directTm,
          ),
        ),
      ],
    );
    try {
      final now = DateTime.utc(2026, 1, 1, 10);
      await db.into(db.quickCaptures).insert(QuickCapturesCompanion.insert(
            id: 'cap-free',
            kind: 'voice',
            filePath: audio.path,
            durationMs: const Value(1000),
            createdAt: now,
            updatedAt: now,
          ));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InboxScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(
        find.widgetWithText(OutlinedButton, l.autoInsertButton),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.upgradeTitle), findsOneWidget);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    }
  });
}

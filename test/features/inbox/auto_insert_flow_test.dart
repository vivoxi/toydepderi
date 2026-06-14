import 'dart:io';

import 'package:drift/drift.dart';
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
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/features/inbox/presentation/auto_insert_provider.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_screen.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_entry_screen.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';

class _UnusedParser implements VoiceParseService {
  @override
  Future<ParsedVoiceEntry> parse(
    String audioFilePath,
    String licenseToken,
    String deviceId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<ParsedVoiceEntry> parseText(
    String text,
    String licenseToken,
    String deviceId,
  ) {
    throw UnimplementedError();
  }
}

class _UnusedTokenProvider implements LicenseTokenProvider {
  @override
  Future<String> deviceId() async => 'device';

  @override
  Future<String> token() async => 'token';
}

class _ReadyAutoInsertNotifier extends AutoInsertNotifier {
  _ReadyAutoInsertNotifier(String captureId, ParsedVoiceEntry result)
      : super(
          parser: _UnusedParser(),
          tokenProvider: _UnusedTokenProvider(),
        ) {
    state = AutoInsertState(
      items: {captureId: AutoInsertReady(result)},
    );
  }
}

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> _seedContact(AppDatabase db) async {
  final now = DateTime.utc(2026, 6, 10, 9);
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
}

void main() {
  testWidgets('ready Auto Insert check saves and links in one tap',
      (tester) async {
    final db = _memoryDb();
    final dir = Directory.systemTemp.createTempSync('auto_insert_flow_');
    final audio = File('${dir.path}/capture.m4a')..writeAsBytesSync([1, 2, 3]);
    const result = ParsedVoiceEntry(
      contactName: 'Aman',
      entryType: 'receivable',
      amount: 12500,
      currency: 'TMT',
      rate: 20,
      date: '2026-06-10',
      note: 'Bazaar note',
    );
    final notifier = _ReadyAutoInsertNotifier('capture-1', result);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        entitlementProvider.overrideWithValue(
          Entitlement(
            plan: Plan.pro,
            expiresAt: DateTime.now().add(const Duration(days: 30)),
          ),
        ),
        autoInsertProvider.overrideWith((_) => notifier),
        autoInsertConfiguredProvider.overrideWithValue(true),
        autoInsertOnlineProvider.overrideWith((_) async => true),
      ],
    );
    final router = GoRouter(
      initialLocation: '/app/inbox',
      routes: [
        GoRoute(
          path: '/app/inbox',
          builder: (_, __) => const InboxScreen(),
        ),
        GoRoute(
          path: '/app/auto-insert/:captureId',
          builder: (_, state) => VoiceEntryScreen(
            captureId: state.pathParameters['captureId'],
            initialResult: state.extra as ParsedVoiceEntry?,
            autoConfirm: state.uri.queryParameters['confirm'] == '1',
          ),
        ),
      ],
    );

    try {
      await _seedContact(db);
      final now = DateTime.utc(2026, 6, 10, 10);
      await db.into(db.quickCaptures).insert(QuickCapturesCompanion.insert(
            id: 'capture-1',
            kind: 'voice',
            filePath: audio.path,
            durationMs: const Value(1000),
            createdAt: now,
            updatedAt: now,
          ));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final l = lookupAppLocalizations(const Locale('ru'));
      expect(find.text(l.autoInsertConfirmTitle), findsOneWidget);
      expect(find.textContaining(l.receivable), findsOneWidget);

      await tester.tap(find.text(l.autoInsertConfirmSave));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if ((await db.select(db.entries).get()).isNotEmpty) break;
      }

      final entries = await db.select(db.entries).get();
      expect(entries, hasLength(1));
      expect(entries.single.amount, 12500);
      expect(entries.single.contactId, 'contact-1');

      final capture = await (db.select(db.quickCaptures)
            ..where((row) => row.id.equals('capture-1')))
          .getSingle();
      expect(capture.status, 'done');
      expect(capture.linkedRecordId, entries.single.id);
      expect(capture.linkedRecordType, 'entry');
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
}

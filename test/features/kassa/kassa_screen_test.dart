import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/localization/app_localizations_ru.dart';
import 'package:toy_depderi/features/kassa/domain/kassa_ledger.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_screen.dart';

Widget _app({required KassaLedger ledger}) {
  return ProviderScope(
    overrides: [
      kassaLedgerProvider.overrideWithValue(ledger),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('ru'),
      home: KassaScreen(),
    ),
  );
}

Widget _view({required KassaLedger ledger}) {
  return ProviderScope(
    overrides: [
      kassaLedgerProvider.overrideWithValue(ledger),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('ru'),
      home: Scaffold(body: KassaView()),
    ),
  );
}

void main() {
  final l = AppLocalizationsRu();

  testWidgets('Pro user sees the cash balance and rows', (tester) async {
    final ledger = KassaLedger(
      openingBalanceTmt: 10000,
      events: [
        KassaEvent(
          id: 'a1',
          kind: KassaSourceKind.adjustmentIn,
          date: DateTime(2026, 6, 1),
          signedAmountTmt: 30000,
          runningBalanceTmt: 40000,
        ),
      ],
      totalInTmt: 30000,
      totalOutTmt: 0,
      closingBalanceTmt: 40000,
    );

    await tester.pumpWidget(_app(ledger: ledger));
    await tester.pumpAndSettle();

    // Balance label and the one movement row are shown.
    expect(find.text(l.kassaBalance), findsOneWidget);
    expect(find.text(l.addCashIn), findsWidgets);
    expect(find.text('400.00 TMT'), findsWidgets);
    expect(find.textContaining('TMT TMT'), findsNothing);
  });

  testWidgets('Kassa is visible without entitlement gate', (tester) async {
    await tester.pumpWidget(_app(ledger: KassaLedger.empty));
    await tester.pumpAndSettle();

    expect(find.text(l.kassaBalance), findsOneWidget);
    expect(find.text(l.upgradeGetPro), findsNothing);
  });

  testWidgets('KassaView shows body without the old add button', (tester) async {
    const ledger = KassaLedger(
      openingBalanceTmt: 10000,
      events: [],
      totalInTmt: 0,
      totalOutTmt: 0,
      closingBalanceTmt: 10000,
    );
    await tester.pumpWidget(_view(ledger: ledger));
    await tester.pumpAndSettle();
    expect(find.text(l.kassaBalance), findsOneWidget);
    expect(find.widgetWithText(FilledButton, l.kassaAdd), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/features/payments/presentation/non_cash_settlement_sheet.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettingsModel> getSettings() async => const AppSettingsModel();
  @override
  Stream<AppSettingsModel> watchSettings() =>
      const Stream<AppSettingsModel>.empty();
  @override
  Future<void> saveSettings(AppSettingsModel settings) async {}
}

Widget _host({required int receivable, required int payable}) => ProviderScope(
      overrides: [
        settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
      ],
      child: MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () => showNonCashSettlementSheet(
                context,
                ref,
                contactId: 'c1',
                openReceivable: receivable,
                openPayable: payable,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  final l = lookupAppLocalizations(const Locale('ru'));

  testWidgets('both sides open shows the side picker', (tester) async {
    await tester.pumpWidget(_host(receivable: 40000, payable: 60000));
    await _openSheet(tester);

    expect(find.text(l.receivableSubtitle), findsOneWidget);
    expect(find.text(l.payableSubtitle), findsOneWidget);
    expect(find.text(l.methodGoods), findsOneWidget);
    expect(find.text(l.methodForgiven), findsOneWidget);
  });

  testWidgets('single side open hides the side picker', (tester) async {
    await tester.pumpWidget(_host(receivable: 0, payable: 60000));
    await _openSheet(tester);

    // No "which side" segmented control.
    expect(find.text(l.receivableSubtitle), findsNothing);
    expect(find.text(l.payableSubtitle), findsNothing);
    // The method picker is still there.
    expect(find.text(l.methodGoods), findsOneWidget);
    expect(find.text(l.methodForgiven), findsOneWidget);
  });

  testWidgets('forgiven prefills the open balance and allows a partial amount',
      (tester) async {
    await tester.pumpWidget(_host(receivable: 0, payable: 100000));
    await _openSheet(tester);

    // Amount starts empty (goods is the default, free amount).
    expect(find.text(centsToInputText(100000)), findsNothing);

    await tester.tap(find.text(l.methodForgiven));
    await tester.pumpAndSettle();

    // Forgiveness defaults to the whole open balance of the (only) payable side.
    expect(find.text(centsToInputText(100000)), findsOneWidget);

    // The user can lower it for a partial waiver.
    await tester.enterText(find.byType(TextField).last, '500');
    await tester.pump();
    expect(find.text('500'), findsOneWidget);
  });
}

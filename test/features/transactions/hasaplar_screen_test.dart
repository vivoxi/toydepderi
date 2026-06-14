import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/localization/app_localizations_ru.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';
import 'package:toy_depderi/features/kassa/domain/kassa_ledger.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_screen.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';
import 'package:toy_depderi/features/transactions/presentation/debts_view.dart';
import 'package:toy_depderi/features/transactions/presentation/hasaplar_screen.dart';

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettingsModel> getSettings() async => const AppSettingsModel();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app() => ProviderScope(
      overrides: [
        contactBalanceItemsProvider.overrideWithValue(const []),
        canUseKassaProvider.overrideWithValue(false),
        kassaLedgerProvider.overrideWithValue(KassaLedger.empty),
        settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ru'),
        home: HasaplarScreen(),
      ),
    );

void main() {
  final l = AppLocalizationsRu();

  testWidgets('sub-tab switch shows debts and kassa', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Default Algy-bergi sub-view.
    expect(find.byType(DebtsView), findsOneWidget);
    expect(find.text(l.navTransactions), findsNothing);
    expect(find.text(l.hasaplarTabDebts), findsWidgets);

    // Switch to Kassa.
    await tester.tap(find.text(l.kassa));
    await tester.pumpAndSettle();
    expect(find.byType(KassaView), findsOneWidget);
  });
}

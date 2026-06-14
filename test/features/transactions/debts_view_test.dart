import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/localization/app_localizations_ru.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';
import 'package:toy_depderi/features/settings/data/settings_repository.dart';
import 'package:toy_depderi/features/settings/domain/app_settings_model.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/transactions/presentation/debts_view.dart';

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettingsModel> getSettings() async => const AppSettingsModel();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Contact _c(String id, String name) => Contact(
      id: id,
      name: name,
      type: ContactType.customer,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

Widget _app(List<ContactBalanceItem> items) => ProviderScope(
      overrides: [
        contactBalanceItemsProvider.overrideWithValue(items),
        settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ru'),
        home: Scaffold(body: DebtsView()),
      ),
    );

void main() {
  final l = AppLocalizationsRu();

  testWidgets('lists contacts with open balances', (tester) async {
    await tester.pumpWidget(_app([
      ContactBalanceItem(contact: _c('1', 'Aman'), receivable: 50000, payable: 0),
      ContactBalanceItem(contact: _c('2', 'Merdan'), receivable: 0, payable: 20000),
    ]));
    await tester.pumpAndSettle();
    expect(find.text('Aman'), findsOneWidget);
    expect(find.text('Merdan'), findsOneWidget);
  });

  testWidgets('shows empty state when nothing is open', (tester) async {
    await tester.pumpWidget(_app(const []));
    await tester.pumpAndSettle();
    expect(find.text(l.emptyEntries), findsOneWidget);
  });
}

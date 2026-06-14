import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/contacts/presentation/contact_detail_screen.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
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

Contact _contact() => Contact(
      id: 'c1',
      name: 'Aman',
      type: ContactType.both,
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
    );

GoRouter _router() => GoRouter(
      initialLocation: '/app/contacts/c1',
      routes: [
        GoRoute(
          path: '/app/contacts/:id',
          builder: (_, state) =>
              ContactDetailScreen(contactId: state.pathParameters['id']!),
        ),
      ],
    );

Widget _host({int receivable = 0, int payable = 0}) => ProviderScope(
      overrides: [
        settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
        contactByIdProvider.overrideWith((ref, id) => Stream.value(_contact())),
        contactTotalReceivableProvider.overrideWith((ref, id) => receivable),
        contactTotalPayableProvider.overrideWith((ref, id) => payable),
        entriesByContactProvider
            .overrideWith((ref, id) => Stream.value(const <Entry>[])),
        paymentsByContactProvider
            .overrideWith((ref, id) => Stream.value(const <Payment>[])),
      ],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router(),
      ),
    );

void main() {
  final l = lookupAppLocalizations(const Locale('ru'));

  /// The screen stacks a tall header card, a combined-history area and the
  /// bottom action bar; give it a phone-sized tall surface so nothing overflows.
  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('renders money actions and explicit credit goods actions',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(find.text(l.actionMoneyIn), findsOneWidget);
    expect(find.text(l.actionMoneyOut), findsOneWidget);
    expect(find.text(l.receivableSubtitle), findsNothing);
    expect(find.text(l.payableSubtitle), findsNothing);
    expect(find.text(l.operationCreditSale), findsOneWidget);
    expect(find.text(l.operationCreditPurchase), findsOneWidget);
    expect(find.text(l.actionGoodsOut), findsNothing);
    expect(find.text(l.actionGoodsIn), findsNothing);
    expect(find.text(l.writeDebtAction), findsNothing);
    expect(find.text(l.settleOtherWay), findsNothing);
  });

  testWidgets('Pul aldym offers cash goods sale or receivable payment',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host(receivable: 10000));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.actionMoneyIn));
    await tester.pumpAndSettle();

    expect(find.text(l.actionIntentTitle), findsOneWidget);
    expect(find.text(l.operationCashGoodsSale), findsOneWidget);
    expect(find.text(l.operationReceivablePayment), findsOneWidget);
    expect(find.text(l.operationCashGoodsPurchase), findsNothing);
    expect(find.text(l.operationPayablePayment), findsNothing);
  });

  testWidgets('Pul berdim offers cash goods purchase or payable payment',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host(payable: 10000));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.actionMoneyOut));
    await tester.pumpAndSettle();

    expect(find.text(l.operationCashGoodsPurchase), findsOneWidget);
    expect(find.text(l.operationPayablePayment), findsOneWidget);
    expect(find.text(l.operationCashGoodsSale), findsNothing);
    expect(find.text(l.operationReceivablePayment), findsNothing);
  });

  testWidgets('credit goods action opens the amount step directly',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.operationCreditSale));
    await tester.pumpAndSettle();

    expect(find.text(l.amount), findsWidgets);
    expect(find.text(l.intentNewDebt), findsNothing);
    expect(find.byKey(const Key('action-first-amount')), findsOneWidget);
  });
}

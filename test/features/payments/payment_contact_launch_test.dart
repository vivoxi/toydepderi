import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/payments/presentation/add_edit_payment_screen.dart';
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

Widget _host({required int receivable, required int payable}) => ProviderScope(
      overrides: [
        settingsDaoProvider.overrideWithValue(_FakeSettingsRepo()),
        allContactsProvider.overrideWith((ref) => Stream.value([_contact()])),
        contactTotalReceivableProvider.overrideWith((ref, id) => receivable),
        contactTotalPayableProvider.overrideWith((ref, id) => payable),
      ],
      child: const MaterialApp(
        locale: Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AddEditPaymentScreen(
          preselectedContactId: 'c1',
          initialDirection: 'received',
        ),
      ),
    );

void main() {
  final l = lookupAppLocalizations(const Locale('ru'));

  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('amount field is autofocused when launched from a contact',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host(receivable: 0, payable: 0));
    await tester.pumpAndSettle();

    // The amount field is the first text input on the form.
    final amount = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(amount.focusNode.hasFocus, isTrue);
  });

  testWidgets('shows the owes-you chip when the contact owes you',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host(receivable: 50000, payable: 0));
    await tester.pumpAndSettle();

    // ru: "{name} должен вам: {amount}"
    expect(find.textContaining('должен вам'), findsOneWidget);
  });

  testWidgets('shows the you-owe chip when you owe the contact',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host(receivable: 0, payable: 30000));
    await tester.pumpAndSettle();

    // ru: "Вы должны {name}: {amount}"
    expect(find.textContaining('Вы должны'), findsOneWidget);
  });

  testWidgets('shows the no-open-debt chip when nothing is owed',
      (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(_host(receivable: 0, payable: 0));
    await tester.pumpAndSettle();

    expect(find.text(l.noOpenDebtChip), findsOneWidget);
  });
}

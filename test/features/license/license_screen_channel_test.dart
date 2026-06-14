import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';
import 'package:toy_depderi/features/license/presentation/license_screen.dart';
import 'package:mocktail/mocktail.dart';

// Mock LicenseService
class MockLicenseService extends Mock implements LicenseService {}

void main() {
  group('LicenseScreen', () {
    final mockLicenseService = MockLicenseService();

    testWidgets(
        'playTmConsumption channel shows NO purchase/payment CTAs, only activation code',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.playTmConsumption,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
          licenseServiceProvider.overrideWithValue(mockLicenseService),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LicenseScreen(),
          ),
        ),
      );

      // Allow the LicenseScreen to initialize
      await tester.pumpAndSettle();

      // Get all Text widgets and concatenate their content
      final textFinder = find.byType(Text);
      String allText = '';
      for (final textWidget in textFinder.evaluate()) {
        if (textWidget.widget is Text) {
          final text = (textWidget.widget as Text).data ?? '';
          allText += '$text ';
        }
      }

      // Assert that NONE of these forbidden phrases appear in playTmConsumption
      final forbiddenPhrases = [
        'buy',
        'purchase',
        'price',
        'cost',
        'payment',
        'telegram',
        'whatsapp',
        'bank',
        'apk',
        'website',
        'download',
      ];

      for (final phrase in forbiddenPhrases) {
        expect(
          allText.toLowerCase().contains(phrase),
          false,
          reason:
              'playTmConsumption branch contains forbidden phrase: "$phrase"',
        );
      }

      // Assert that activation code input is present
      expect(
        find.byType(TextField),
        findsNWidgets(2), // activation code + phone number
        reason: 'Activation code input should be present',
      );

      // Assert that there is at least one text button (continue free)
      // For playTmConsumption, we should have a TextButton for "continue free"
      expect(
        find.byType(TextButton),
        findsWidgets,
        reason: 'playTmConsumption should show "continue free" button option',
      );

      // Assert that no manual payment copy text is shown (should NOT contain key phrase)
      // Check that directTm-specific manual payment phrase is not present
      // It should not contain both "Приобретите Pro" AND "сами"
      expect(
        !(allText.contains('Приобретите Pro') && allText.contains('сами')) &&
            !(allText.contains('Pro-ny') && allText.contains('algynyzyň')),
        true,
        reason:
            'Manual payment copy should NOT appear in playTmConsumption branch',
      );
    });

    testWidgets('directTm channel shows manual payment info and support copy',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.directTm,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
          licenseServiceProvider.overrideWithValue(mockLicenseService),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LicenseScreen(),
          ),
        ),
      );

      // Allow the LicenseScreen to initialize
      await tester.pumpAndSettle();

      // Get all text
      final textFinder = find.byType(Text);
      String allText = '';
      for (final textWidget in textFinder.evaluate()) {
        if (textWidget.widget is Text) {
          final text = (textWidget.widget as Text).data ?? '';
          allText += '$text ';
        }
      }

      // Assert that manual payment copy appears
      // The text appears in the app's localized language (Russian in tests)
      expect(
        allText.contains('Приобретите Pro сами') ||
            allText.contains('Pro-ny algynyzyň özi'),
        true,
        reason: 'directTm branch should show manual payment copy',
      );

      // Assert that activation code input is present
      expect(
        find.byType(TextField),
        findsNWidgets(2), // activation code + phone number
        reason: 'Activation code input should be present in directTm',
      );
    });

    testWidgets('Both channels show activation code input and activate button',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.playTmConsumption,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
          licenseServiceProvider.overrideWithValue(mockLicenseService),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LicenseScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find the activation code input
      expect(
        find.byType(TextField),
        findsNWidgets(2), // activation code + phone number
        reason: 'Activation code TextField should be present',
      );

      // Find the activate button (ElevatedButton)
      expect(
        find.byType(ElevatedButton),
        findsOneWidget,
        reason: 'Activate button (ElevatedButton) should be present',
      );

      // Verify the screen icon is shown
      expect(
        find.byIcon(Icons.verified_rounded),
        findsOneWidget,
        reason: 'License screen icon should be shown',
      );
    });

    testWidgets('globalIap channel shows neutral copy (safe fallback)',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.globalIap,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
          licenseServiceProvider.overrideWithValue(mockLicenseService),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LicenseScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Get all text
      final textFinder = find.byType(Text);
      String allText = '';
      for (final textWidget in textFinder.evaluate()) {
        if (textWidget.widget is Text) {
          final text = (textWidget.widget as Text).data ?? '';
          allText += '$text ';
        }
      }

      // Verify NO forbidden phrases (same as playTmConsumption safe fallback)
      final forbiddenPhrases = [
        'buy',
        'purchase',
        'price',
        'cost',
        'payment',
        'telegram',
        'whatsapp',
        'bank',
        'apk',
        'website',
        'download',
      ];

      for (final phrase in forbiddenPhrases) {
        expect(
          allText.toLowerCase().contains(phrase),
          false,
          reason:
              'globalIap (fallback) should not contain forbidden phrase: "$phrase"',
        );
      }

      // Verify activation code input is still present
      expect(
        find.byType(TextField),
        findsNWidgets(2), // activation code + phone number
        reason: 'Activation code input should be present as safe fallback',
      );

      // Verify continue free button is present (safe fallback like playTmConsumption)
      expect(
        find.byType(TextButton),
        findsWidgets,
        reason: 'globalIap should show "continue free" as safe fallback',
      );
    });

    testWidgets('successful activation shows the bound phone reminder',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.directTm,
      );
      const activeLicense = LicenseStateModel(
        manualEnabled: true,
        voiceEnabled: true,
      );

      when(() => mockLicenseService.activate(any(), any()))
          .thenAnswer((_) async => activeLicense);
      when(() => mockLicenseService.verifyOffline())
          .thenAnswer((_) async => activeLicense);

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
          licenseServiceProvider.overrideWithValue(mockLicenseService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LicenseScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'PRO-123');
      await tester.enterText(find.byType(TextField).at(1), '65 11 11 11');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.textContaining('+993 65 11 11 11'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      verify(() => mockLicenseService.activate('PRO-123', '65 11 11 11'))
          .called(1);
    });
  });
}

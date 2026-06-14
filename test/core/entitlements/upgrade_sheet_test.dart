import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';

void main() {
  group('UpgradeSheet', () {
    testWidgets(
        'playTmConsumption channel shows NO purchase/payment CTAs, only activation code and continue',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.playTmConsumption,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(
                child: _TestButton(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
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

      // Assert that NONE of these forbidden strings appear in playTmConsumption
      final forbiddenPhrases = [
        'buy',
        'purchase',
        'price',
        'cost',
        'payment',
        'Telegram',
        'WhatsApp',
        'bank',
        'APK',
        'website',
        'download',
      ];

      for (final phrase in forbiddenPhrases) {
        expect(
          allText.toLowerCase().contains(phrase.toLowerCase()),
          false,
          reason:
              'playTmConsumption branch contains forbidden phrase: $phrase',
        );
      }

      // Assert that the upgrade sheet title appears (proves the sheet was shown)
      expect(find.text('Toý depderi Pro'), findsWidgets);
    });

    testWidgets('directTm channel shows Pro benefits message',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.directTm,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(
                child: _TestButton(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Verify upgrade sheet appears for directTm
      expect(find.text('Toý depderi Pro'), findsWidgets);
    });

    testWidgets('guardedAdd shows upgrade sheet when canAdd is false',
        (WidgetTester tester) async {
      const runtimeConfig = RuntimeConfig(
        distributionChannel: DistributionChannel.directTm,
      );

      final container = ProviderContainer(
        overrides: [
          runtimeConfigProvider.overrideWithValue(runtimeConfig),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(
                child: Consumer(
                  builder: (context, ref, _) {
                    return ElevatedButton(
                      onPressed: () => guardedAdd(
                        context,
                        ref,
                        canAdd: false,
                        route: '/add',
                        reason: 'Free limit reached',
                      ),
                      child: const Text('Add'),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Verify upgrade sheet appeared with reason text
      expect(find.text('Free limit reached'), findsOneWidget);
    });
  });
}

class _TestButton extends ConsumerWidget {
  const _TestButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () => showUpgradeSheet(
        context,
        ref,
        reason: 'Free limit reached',
      ),
      child: const Text('Show Sheet'),
    );
  }
}

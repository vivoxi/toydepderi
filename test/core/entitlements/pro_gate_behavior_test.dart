import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';

/// Behaviour test for the Pro-gate pattern wired onto Excel export, IOU share,
/// cloud backup, voice and Smart Add (P5.1–P5.3). Each of those call sites uses
/// the same shape: `if (!entitlement.can(feature)) { showUpgradeSheet(...);
/// return; } <run action>`. This test exercises that exact pattern against the
/// real [showUpgradeSheet] + real [Entitlement.can], with [entitlementProvider]
/// overridden Free vs Pro. (The screen-level wiring is identical and verified by
/// inspection; the Play-TM no-CTA compliance is covered in upgrade_sheet_test.)
void main() {
  const directTm = RuntimeConfig(
    distributionChannel: DistributionChannel.directTm,
  );

  Future<bool> pumpGatedAction(
    WidgetTester tester, {
    required Entitlement entitlement,
    required ProFeature feature,
  }) async {
    var actionRan = false;
    final container = ProviderContainer(
      overrides: [
        runtimeConfigProvider.overrideWithValue(directTm),
        entitlementProvider.overrideWithValue(entitlement),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: Consumer(
                builder: (context, ref, _) => ElevatedButton(
                  onPressed: () async {
                    // Exactly the production gate pattern.
                    if (!ref.read(entitlementProvider).can(feature)) {
                      await showUpgradeSheet(context, ref,
                          reason: 'gated action');
                      return;
                    }
                    actionRan = true;
                  },
                  child: const Text('Do Pro action'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    return actionRan;
  }

  group('Pro gate behaviour', () {
    testWidgets('Free user: action blocked, upgrade sheet shown', (tester) async {
      final ran = await pumpGatedAction(
        tester,
        entitlement: const Entitlement(plan: Plan.free),
        feature: ProFeature.excelExport,
      );
      expect(ran, isFalse, reason: 'the gated action must not run for Free');
      expect(find.text('gated action'), findsOneWidget,
          reason: 'the upgrade sheet (with the reason) must be shown');
      expect(find.text('Toý depderi Pro'), findsWidgets);
    });

    testWidgets('Pro user: action runs, no upgrade sheet', (tester) async {
      final ran = await pumpGatedAction(
        tester,
        entitlement: Entitlement(
          plan: Plan.pro,
          expiresAt: DateTime.now().add(const Duration(days: 365)),
        ),
        feature: ProFeature.excelExport,
      );
      expect(ran, isTrue, reason: 'Pro must run the gated action');
      expect(find.text('gated action'), findsNothing,
          reason: 'no upgrade sheet for Pro');
    });

    testWidgets('Grandfathered free: action runs (pro-equivalent)', (tester) async {
      final ran = await pumpGatedAction(
        tester,
        entitlement: const Entitlement(plan: Plan.free, grandfathered: true),
        feature: ProFeature.cloudBackup,
      );
      expect(ran, isTrue);
      expect(find.text('gated action'), findsNothing);
    });

    testWidgets('Active trial: voice action runs', (tester) async {
      final ran = await pumpGatedAction(
        tester,
        entitlement: Entitlement(
          plan: Plan.proTrial,
          expiresAt: DateTime.now().add(const Duration(days: 10)),
        ),
        feature: ProFeature.voice,
      );
      expect(ran, isTrue);
    });

    testWidgets('Free user blocked for voice', (tester) async {
      final ran = await pumpGatedAction(
        tester,
        entitlement: const Entitlement(plan: Plan.free),
        feature: ProFeature.voice,
      );
      expect(ran, isFalse);
      expect(find.text('gated action'), findsOneWidget);
    });

    testWidgets('Free user blocked for Smart Add', (tester) async {
      final ran = await pumpGatedAction(
        tester,
        entitlement: const Entitlement(plan: Plan.free),
        feature: ProFeature.smartAdd,
      );
      expect(ran, isFalse);
      expect(find.text('gated action'), findsOneWidget);
    });
  });
}

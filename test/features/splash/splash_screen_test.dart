import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/entitlements/entitlement_bootstrap.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/splash/presentation/splash_screen.dart';

void main() {
  testWidgets(
      'splash routes onward even when entitlement bootstrap never completes',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
        GoRoute(
            path: '/onboarding',
            builder: (_, __) =>
                const Scaffold(body: Center(child: Text('ROUTED')))),
        GoRoute(
            path: '/pin',
            builder: (_, __) =>
                const Scaffold(body: Center(child: Text('ROUTED')))),
        GoRoute(
            path: '/app/dashboard',
            builder: (_, __) =>
                const Scaffold(body: Center(child: Text('ROUTED')))),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // A bootstrap that NEVER resolves. If the splash awaited it (the old
          // behaviour), it would be stuck on the splash forever. The fix runs it
          // in the background, so routing must still happen.
          entitlementBootstrapProvider
              .overrideWith((ref) => Completer<void>().future),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

    // First frame: still on the splash, not yet routed.
    await tester.pump();
    expect(find.text('Toý depderi'), findsOneWidget);
    expect(find.text('ROUTED'), findsNothing);

    // Advance past the entrance-animation hold (~600ms).
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Routed away from the splash despite the never-completing bootstrap.
    expect(find.text('Toý depderi'), findsNothing);
    expect(find.text('ROUTED'), findsOneWidget);
  });
}

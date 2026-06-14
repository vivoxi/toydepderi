import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/auth/presentation/pin_provider.dart';
import 'package:toy_depderi/features/auth/presentation/pin_screen.dart';
import 'package:toy_depderi/features/budget/presentation/byujet_screen.dart';
import 'package:toy_depderi/features/more/presentation/basga_screen.dart';
import 'package:toy_depderi/features/gifts/presentation/sowgatlar_screen.dart';
import 'package:toy_depderi/features/guests/presentation/myhmanlar_screen.dart';
import 'package:toy_depderi/features/guide/presentation/guide_screen.dart';
import 'package:toy_depderi/features/license/presentation/license_screen.dart';
import 'package:toy_depderi/features/onboarding/presentation/onboarding_provider.dart';
import 'package:toy_depderi/features/onboarding/presentation/onboarding_screen.dart';
import 'package:toy_depderi/features/settings/presentation/settings_screen.dart';
import 'package:toy_depderi/features/setup/presentation/setup_screen.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_screen.dart';
import 'package:toy_depderi/features/splash/presentation/splash_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<bool>(pinProvider, (_, __) => notifyListeners());
    ref.listen<bool>(onboardingSeenProvider, (_, __) => notifyListeners());
    ref.listen<Entitlement>(entitlementProvider, (_, __) => notifyListeners());
    ref.listen(activeToyProvider, (_, __) => notifyListeners());
  }
}

final _routerRefreshNotifierProvider = Provider<_RouterRefreshNotifier>((ref) {
  return _RouterRefreshNotifier(ref);
});

/// Pure redirect decision logic, testable without GoRouter.
///
/// Onboarding and PIN gates; license is a normal screen, not a gate.
/// - If onboarding not seen and not already on it, redirect to onboarding.
/// - Else if onboarding seen but PIN required and not on pin/license, redirect to pin.
/// - Else if authenticated/onboarded and on a gate screen, redirect to home.
/// - Otherwise, no redirect.
String? resolveRedirect({
  required bool isAuthenticated,
  required bool onboardingSeen,
  required String location,
  bool celebrationConfigured = true,
}) {
  final isOnLicense = location == '/license';
  final isOnPin = location == '/pin';
  final isOnSplash = location == '/';
  final isOnOnboarding = location == '/onboarding';
  final isOnSetup = location == '/setup';

  if (!onboardingSeen && !isOnOnboarding && !isOnSplash) {
    return '/onboarding';
  }

  if (onboardingSeen &&
      !isAuthenticated &&
      !isOnPin &&
      !isOnOnboarding &&
      !isOnSplash &&
      !isOnLicense) {
    return '/pin';
  }

  if (isAuthenticated && onboardingSeen && (isOnPin || isOnOnboarding)) {
    return '/app/home';
  }

  // Celebration setup gate: an authenticated, onboarded user whose active toý
  // has no celebrationKind must pick one before using the app.
  if (isAuthenticated &&
      onboardingSeen &&
      !celebrationConfigured &&
      !isOnSetup &&
      !isOnSplash &&
      !isOnLicense) {
    return '/setup';
  }

  if (isAuthenticated && onboardingSeen && celebrationConfigured && isOnSetup) {
    return '/app/home';
  }

  return null;
}

/// Active bottom-nav index for a location.
int navIndexForLocation(String location) {
  if (location.startsWith('/app/myhmanlar')) return 1;
  if (location.startsWith('/app/sowgatlar')) return 2;
  if (location.startsWith('/app/byujet')) return 3;
  // Settings is reached from inside the Başga hub, so keep that tab lit there.
  if (location.startsWith('/app/basga') ||
      location.startsWith('/app/settings')) {
    return 4;
  }
  return 0;
}

class _MainShell extends ConsumerWidget {
  final Widget child;
  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = navIndexForLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            decoration: BoxDecoration(
              color: AppColors.dark,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: l.navDashboard,
                  isActive: currentIndex == 0,
                  onTap: () => context.go('/app/home'),
                ),
                _NavItem(
                  icon: Icons.people_alt_rounded,
                  label: 'Myhmanlar',
                  isActive: currentIndex == 1,
                  onTap: () => context.go('/app/myhmanlar'),
                ),
                _NavItem(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Sowgatlar',
                  isActive: currentIndex == 2,
                  onTap: () => context.go('/app/sowgatlar'),
                ),
                _NavItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Býujet',
                  isActive: currentIndex == 3,
                  onTap: () => context.go('/app/byujet'),
                ),
                _NavItem(
                  icon: Icons.grid_view_rounded,
                  label: 'Başga',
                  isActive: currentIndex == 4,
                  onTap: () => context.go('/app/basga'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: isActive,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon,
                    size: 22,
                    color: isActive ? AppColors.onDarkPos : AppColors.onDark2),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.onDarkPos : AppColors.onDark2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(_routerRefreshNotifierProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isAuthenticated = ref.read(pinProvider);
      final onboardingSeen = ref.read(onboardingSeenProvider);
      final toyAsync = ref.read(activeToyProvider);
      // While the toý is still loading, treat as configured so we don't bounce
      // to /setup prematurely; the refresh listener re-runs this once it loads.
      final celebrationConfigured =
          toyAsync.hasValue ? toyAsync.value?.celebrationKind != null : true;

      return resolveRedirect(
        isAuthenticated: isAuthenticated,
        onboardingSeen: onboardingSeen,
        celebrationConfigured: celebrationConfigured,
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/license', builder: (_, __) => const LicenseScreen()),
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/pin', builder: (_, __) => const PinScreen()),
      GoRoute(path: '/setup', builder: (_, __) => const SetupScreen()),
      GoRoute(path: '/guide', builder: (_, __) => const GuideScreen()),
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(path: '/app/home', builder: (_, __) => const ToyScreen()),
          GoRoute(
              path: '/app/myhmanlar',
              builder: (_, __) => const MyhmanlarScreen()),
          GoRoute(
              path: '/app/sowgatlar',
              builder: (_, __) => const SowgatlarScreen()),
          GoRoute(
              path: '/app/byujet', builder: (_, __) => const ByujetScreen()),
          GoRoute(
              path: '/app/basga', builder: (_, __) => const BasgaScreen()),
          GoRoute(
              path: '/app/settings',
              builder: (_, __) => const SettingsScreen()),
        ],
      ),
    ],
  );
});

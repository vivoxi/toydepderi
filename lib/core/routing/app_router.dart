import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/add_sheet.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';
import 'package:toy_depderi/features/auth/presentation/pin_provider.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_providers.dart';
import 'package:toy_depderi/features/contacts/presentation/add_edit_contact_screen.dart';
import 'package:toy_depderi/features/contacts/presentation/contact_detail_screen.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_list_screen.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_screen.dart';
import 'package:toy_depderi/features/guide/presentation/guide_screen.dart';
import 'package:toy_depderi/features/entries/presentation/add_edit_entry_screen.dart';
import 'package:toy_depderi/features/payments/presentation/add_edit_payment_screen.dart';
import 'package:toy_depderi/features/auth/presentation/pin_screen.dart';
import 'package:toy_depderi/features/license/presentation/license_screen.dart';
import 'package:toy_depderi/features/recycle_bin/presentation/recycle_bin_screen.dart';
import 'package:toy_depderi/features/reports/presentation/reports_screen.dart';
import 'package:toy_depderi/features/settings/presentation/settings_screen.dart';
import 'package:toy_depderi/features/splash/presentation/splash_screen.dart';
import 'package:toy_depderi/features/transactions/presentation/hasaplar_screen.dart';
import 'package:toy_depderi/features/onboarding/presentation/onboarding_provider.dart';
import 'package:toy_depderi/features/onboarding/presentation/onboarding_screen.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_screen.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_screen.dart';
import 'package:toy_depderi/features/smart_add/presentation/smart_add_screen.dart';
import 'package:toy_depderi/features/expenses/presentation/add_edit_expense_screen.dart';
import 'package:toy_depderi/features/expenses/presentation/expenses_screen.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_screen.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_entry_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<bool>(pinProvider, (_, __) => notifyListeners());
    ref.listen<bool>(onboardingSeenProvider, (_, __) => notifyListeners());
    ref.listen<Entitlement>(entitlementProvider, (_, __) => notifyListeners());
  }
}

final _routerRefreshNotifierProvider = Provider<_RouterRefreshNotifier>((ref) {
  return _RouterRefreshNotifier(ref);
});

/// Pure redirect decision logic, testable without GoRouter.
///
/// Free users (no license) can enter the app. License gate is removed.
/// Onboarding and PIN gates remain, decoupled from license status.
///
/// - If onboarding not seen and not already on it, redirect to onboarding.
/// - Else if onboarding seen but PIN required and not already on pin/license, redirect to pin.
/// - Else if authenticated/onboarded and on gate screens, redirect to dashboard.
/// - Otherwise, no redirect (allow current location).
///
/// Note: [isAuthenticated] = pinProvider state (true = PIN not required OR PIN verified).
/// License screen is a normal screen, not a gate; users can visit it at any time.
String? resolveRedirect({
  required bool isAuthenticated,
  required bool onboardingSeen,
  required String location,
}) {
  final isOnLicense = location == '/license';
  final isOnPin = location == '/pin';
  final isOnSplash = location == '/';
  final isOnOnboarding = location == '/onboarding';

  // Onboarding gate: not seen and not on onboarding screen → redirect to onboarding
  if (!onboardingSeen && !isOnOnboarding && !isOnSplash) {
    return '/onboarding';
  }

  // PIN gate: onboarding seen but PIN not verified, and not on pin/license/onboarding
  // (License is a normal screen; don't redirect away from it)
  if (onboardingSeen &&
      !isAuthenticated &&
      !isOnPin &&
      !isOnOnboarding &&
      !isOnSplash &&
      !isOnLicense) {
    return '/pin';
  }

  // Exit gate screens: authenticated and onboarded, but on a gate screen
  // License is a normal screen, not a gate; users can visit it anytime
  if (isAuthenticated && onboardingSeen && (isOnPin || isOnOnboarding)) {
    return '/app/dashboard';
  }

  return null; // no redirect
}

/// Active bottom-nav index for a location; -1 = none highlighted.
int navIndexForLocation(String location) {
  if (location.startsWith('/app/transactions') ||
      location.startsWith('/app/payments') ||
      location.startsWith('/app/entries') ||
      location.startsWith('/app/expenses') ||
      location.startsWith('/app/kassa')) {
    return 1;
  }
  if (location.startsWith('/app/inbox') ||
      location.startsWith('/app/capture')) {
    return 2;
  }
  return _navIndexFallback(location);
}

/// The Notes (capture) surface — Pro-only. Deep links here are blocked for
/// Free users by the router redirect.
bool _isNotesLocation(String location) {
  return location.startsWith('/app/inbox') ||
      location.startsWith('/app/capture') ||
      location.startsWith('/app/smart-add') ||
      location.startsWith('/app/voice') ||
      location.startsWith('/app/auto-insert');
}

int _navIndexFallback(String location) {
  if (location.startsWith('/app/contacts')) return 3;
  if (location.startsWith('/app/settings')) return -1;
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
    final canUseNotes = ref.watch(canUseNotesProvider);
    final pendingNotes = canUseNotes
        ? ref.watch(pendingCaptureCountProvider).valueOrNull ?? 0
        : 0;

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
                  onTap: () => context.go('/app/dashboard'),
                ),
                _NavItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: l.navHasaplar,
                  isActive: currentIndex == 1,
                  onTap: () => context.go('/app/transactions'),
                ),
                _CenterAddButton(onTap: () => showAddSheet(context, ref)),
                _NavItem(
                  icon: canUseNotes
                      ? Icons.sticky_note_2_outlined
                      : Icons.lock_outline_rounded,
                  label: l.navNotes,
                  isActive: currentIndex == 2,
                  badgeCount: pendingNotes,
                  onTap: () {
                    if (canUseNotes) {
                      context.go('/app/inbox');
                    } else {
                      showUpgradeSheet(context, ref,
                          reason: l.upgradeProFeature);
                    }
                  },
                ),
                _NavItem(
                  icon: Icons.people_alt_rounded,
                  label: l.navContacts,
                  isActive: currentIndex == 3,
                  onTap: () => context.go('/app/contacts'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CenterAddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Semantics(
      label: l.addSheetOpen,
      button: true,
      child: PressableScale(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: const BoxDecoration(
              color: AppColors.primary, shape: BoxShape.circle),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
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
  final int badgeCount;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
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
                Stack(clipBehavior: Clip.none, children: [
                  Icon(icon,
                      size: 22,
                      color:
                          isActive ? AppColors.onDarkPos : AppColors.onDark2),
                  if (badgeCount > 0)
                    Positioned(
                      top: -4,
                      right: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        constraints:
                            const BoxConstraints(minWidth: 15, minHeight: 15),
                        decoration: BoxDecoration(
                            color: AppColors.negative,
                            borderRadius: BorderRadius.circular(999)),
                        alignment: Alignment.center,
                        child: Text('$badgeCount',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ),
                ]),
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
      // Use ref.read (not ref.watch) — redirect is synchronous
      final isAuthenticated = ref.read(pinProvider);
      final onboardingSeen = ref.read(onboardingSeenProvider);

      final base = resolveRedirect(
        isAuthenticated: isAuthenticated,
        onboardingSeen: onboardingSeen,
        location: state.matchedLocation,
      );
      if (base != null) return base;

      // Notes (the capture inbox) is Pro-only. The nav tab + dashboard
      // shortcuts surface the upgrade sheet; this redirect is the safety net
      // that blocks deep links / stale routes for Free users.
      if (_isNotesLocation(state.matchedLocation) &&
          !ref.read(canUseNotesProvider)) {
        return '/app/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/license', builder: (_, __) => const LicenseScreen()),
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/pin', builder: (_, __) => const PinScreen()),
      GoRoute(path: '/guide', builder: (_, __) => const GuideScreen()),
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
              path: '/app/dashboard',
              builder: (_, __) => const DashboardScreen()),
          GoRoute(
              path: '/app/contacts',
              builder: (_, __) => const ContactsListScreen()),
          // /app/contacts/add MUST come before /app/contacts/:id
          GoRoute(
              path: '/app/contacts/add',
              builder: (_, __) => const AddEditContactScreen()),
          GoRoute(
            path: '/app/contacts/:id',
            builder: (_, state) =>
                ContactDetailScreen(contactId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/app/contacts/:id/edit',
            builder: (_, state) =>
                AddEditContactScreen(contactId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/app/transactions',
            builder: (_, state) =>
                HasaplarScreen(initialTab: state.uri.queryParameters['tab']),
          ),
          GoRoute(
            path: '/app/entries/new',
            builder: (_, state) => AddEditEntryScreen(
              preselectedContactId: state.uri.queryParameters['contactId'],
              initialType: state.uri.queryParameters['type'],
              captureId: state.uri.queryParameters['captureId'],
            ),
          ),
          GoRoute(
            path: '/app/entries/:id/edit',
            builder: (_, state) => AddEditEntryScreen(
              entryId: state.pathParameters['id'],
              preselectedContactId: state.uri.queryParameters['contactId'],
            ),
          ),
          GoRoute(
            path: '/app/payments/new',
            builder: (_, state) => AddEditPaymentScreen(
              preselectedContactId: state.uri.queryParameters['contactId'],
              initialDirection: state.uri.queryParameters['direction'],
              initialMethod: state.uri.queryParameters['method'],
              captureId: state.uri.queryParameters['captureId'],
            ),
          ),
          GoRoute(
            path: '/app/payments/:id/edit',
            builder: (_, state) => AddEditPaymentScreen(
              paymentId: state.pathParameters['id'],
              preselectedContactId: state.uri.queryParameters['contactId'],
            ),
          ),
          GoRoute(
              path: '/app/expenses',
              builder: (_, state) => ExpensesScreen(
                  categoryId: state.uri.queryParameters['categoryId'])),
          GoRoute(
            path: '/app/expenses/new',
            builder: (_, state) => AddEditExpenseScreen(
              captureId: state.uri.queryParameters['captureId'],
            ),
          ),
          GoRoute(
            path: '/app/expenses/:id/edit',
            builder: (_, state) => AddEditExpenseScreen(
              expenseId: state.pathParameters['id'],
            ),
          ),
          GoRoute(path: '/app/kassa', builder: (_, __) => const KassaScreen()),
          GoRoute(
            path: '/app/auto-insert/:captureId',
            builder: (_, state) => VoiceEntryScreen(
              captureId: state.pathParameters['captureId'],
              initialResult: state.extra as ParsedVoiceEntry?,
              autoConfirm: state.uri.queryParameters['confirm'] == '1',
            ),
          ),
          GoRoute(path: '/app/voice', redirect: (_, __) => '/app/inbox'),
          GoRoute(path: '/app/inbox', builder: (_, __) => const InboxScreen()),
          GoRoute(
              path: '/app/capture', builder: (_, __) => const CaptureScreen()),
          GoRoute(
              path: '/app/smart-add',
              builder: (_, __) => const SmartAddScreen()),
          GoRoute(
              path: '/app/reports', builder: (_, __) => const ReportsScreen()),
          GoRoute(
              path: '/app/settings',
              builder: (_, __) => const SettingsScreen()),
          GoRoute(
              path: '/app/recycle-bin',
              builder: (_, __) => const RecycleBinScreen()),
        ],
      ),
    ],
  );
});

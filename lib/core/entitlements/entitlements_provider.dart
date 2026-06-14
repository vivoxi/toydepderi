import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/core/entitlements/debug_plan_override.dart';
import 'package:toy_depderi/core/entitlements/entitlement_engine.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/features/license/presentation/license_provider.dart';

// ── Trial state (wired by entitlementBootstrapProvider at startup) ───────────

typedef TrialState = ({Plan plan, DateTime expiresAt});

/// Trial state, wired by entitlementBootstrapProvider at startup.
/// On lapse: verifyOffline() returns null on next launch, trialStateProvider stays null.
/// Data remains intact and viewable, user reverts to Free automatically.
final trialStateProvider = StateProvider<TrialState?>((ref) => null);

// ── Grandfathering state ─────────────────────────────────────────────────────

/// Set during first-launch bootstrap if the device held pre-monetization data.
/// For Toý (a fresh app) this is effectively always false; kept for parity with
/// the shared entitlement engine.
final grandfatheredProvider = StateProvider<bool>((ref) => false);

// ── Entitlement resolution ──────────────────────────────────────────────────

/// The resolved entitlement for the current device, accounting for
/// license, trial, grandfathering, and debug overrides.
///
/// NOTE: the trader-domain count/cap providers (entries, payments, expenses,
/// kassa, contacts) were removed with the hasap domain. Toý's own Free-tier
/// caps (if any) will be defined against the Toý schema when that lands.
final entitlementProvider = Provider<Entitlement>((ref) {
  final license = ref.watch(licenseProvider);
  final trialState = ref.watch(trialStateProvider);
  final grandfathered = ref.watch(grandfatheredProvider);

  final resolved = resolveEntitlement(
    license: license,
    trialPlan: trialState?.plan,
    trialExpiresAt: trialState?.expiresAt,
    grandfathered: grandfathered,
  );

  // Apply debug override (dev builds only; release builds never override)
  return applyDebugPlanOverride(
    resolved,
    define: const String.fromEnvironment('DEBUG_PLAN'),
  );
});

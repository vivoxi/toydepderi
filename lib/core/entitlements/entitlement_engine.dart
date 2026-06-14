import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

/// Pure resolver: composes the three entitlement inputs into one [Entitlement].
///
/// Priority (highest wins): active paid license → active trial → grandfathered
/// install → Free. Offline-verifiable; takes no I/O.
Entitlement resolveEntitlement({
  required LicenseStateModel license,
  required Plan? trialPlan,
  required DateTime? trialExpiresAt,
  required bool grandfathered,
}) {
  // 1. Active paid license.
  if (license.isActive) {
    return Entitlement(plan: Plan.pro, expiresAt: license.expiresAt);
  }
  // 2. Active trial.
  if (trialPlan == Plan.proTrial &&
      trialExpiresAt != null &&
      trialExpiresAt.isAfter(DateTime.now())) {
    return Entitlement(plan: Plan.proTrial, expiresAt: trialExpiresAt);
  }
  // 3. Free — grandfathered only affects this branch.
  return Entitlement(plan: Plan.free, grandfathered: grandfathered);
}

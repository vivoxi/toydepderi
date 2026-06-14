import 'package:flutter/foundation.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';

/// Applies a compile-time DEBUG_PLAN override to the resolved entitlement
/// in development builds. Allows testing Free/trial states despite the
/// debug LicenseServiceMock forcing Pro in mock scenarios.
///
/// - Only active when [isDebug] is true AND [define] is one of free/pro/pro_trial.
/// - Release builds (where [isDebug] is false) always return [base] unchanged.
/// - Unknown [define] returns [base] unchanged.
Entitlement applyDebugPlanOverride(
  Entitlement base, {
  String? define,
  bool isDebug = kDebugMode,
}) {
  if (!isDebug || define == null || define.isEmpty) {
    return base;
  }

  final now = DateTime.now();

  switch (define.toLowerCase()) {
    case 'free':
      return const Entitlement(plan: Plan.free);
    case 'pro':
      return Entitlement(
        plan: Plan.pro,
        expiresAt: now.add(const Duration(days: 365)),
      );
    case 'pro_trial':
      return Entitlement(
        plan: Plan.proTrial,
        expiresAt: now.add(const Duration(days: 30)),
      );
    default:
      return base;
  }
}

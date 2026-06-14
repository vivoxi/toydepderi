import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/entitlements/debug_plan_override.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';

void main() {
  group('debug_plan_override', () {
    test('1 — isDebug=false returns base unchanged regardless of define', () {
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: 'pro',
        isDebug: false,
      );
      expect(result.plan, Plan.free);
      expect(result == base, true);
    });

    test('2 — define=null returns base unchanged', () {
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: null,
        isDebug: true,
      );
      expect(result.plan, Plan.free);
      expect(result == base, true);
    });

    test('3 — define=empty string returns base unchanged', () {
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: '',
        isDebug: true,
      );
      expect(result.plan, Plan.free);
      expect(result == base, true);
    });

    test("4 — define='free' returns Plan.free", () {
      const base = Entitlement(plan: Plan.pro);
      final result = applyDebugPlanOverride(
        base,
        define: 'free',
        isDebug: true,
      );
      expect(result.plan, Plan.free);
      expect(result.expiresAt, isNull);
      expect(result.grandfathered, false);
    });

    test("5 — define='pro' returns Plan.pro with 1 year expiry", () {
      final now = DateTime.now();
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: 'pro',
        isDebug: true,
      );
      expect(result.plan, Plan.pro);
      expect(result.expiresAt, isNotNull);
      final days = result.expiresAt!.difference(now).inDays;
      expect(days, greaterThanOrEqualTo(364)); // ~365 days
      expect(days, lessThanOrEqualTo(365));
    });

    test("6 — define='pro_trial' returns Plan.proTrial with 30 day expiry", () {
      final now = DateTime.now();
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: 'pro_trial',
        isDebug: true,
      );
      expect(result.plan, Plan.proTrial);
      expect(result.expiresAt, isNotNull);
      final days = result.expiresAt!.difference(now).inDays;
      expect(days, greaterThanOrEqualTo(29)); // ~30 days
      expect(days, lessThanOrEqualTo(30));
    });

    test('7 — define case-insensitive (uppercase)', () {
      const base = Entitlement(plan: Plan.pro);
      final result = applyDebugPlanOverride(
        base,
        define: 'FREE',
        isDebug: true,
      );
      expect(result.plan, Plan.free);
    });

    test('8 — define case-insensitive (mixed case)', () {
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: 'Pro',
        isDebug: true,
      );
      expect(result.plan, Plan.pro);
    });

    test('9 — unknown define returns base unchanged', () {
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: 'invalid_plan',
        isDebug: true,
      );
      expect(result == base, true);
    });

    test('10 — free override preserves grandfathered=false', () {
      final result = applyDebugPlanOverride(
        const Entitlement(plan: Plan.pro, grandfathered: true),
        define: 'free',
        isDebug: true,
      );
      expect(result.grandfathered, false);
    });

    test("11 — 'pro_trial' (underscore variant) recognized", () {
      const base = Entitlement(plan: Plan.free);
      final result = applyDebugPlanOverride(
        base,
        define: 'pro_trial',
        isDebug: true,
      );
      expect(result.plan, Plan.proTrial);
    });

    test('12 — defines are independent of base state', () {
      final expiredPro = Entitlement(
        plan: Plan.pro,
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      final result = applyDebugPlanOverride(
        expiredPro,
        define: 'free',
        isDebug: true,
      );
      expect(result.plan, Plan.free);
      expect(result.isPro, false);
      expect(result.capsApply, true);
    });
  });
}

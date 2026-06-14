import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/entitlements/entitlement_engine.dart';
import 'package:toy_depderi/core/entitlements/free_limits.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

void main() {
  final future = DateTime.now().add(const Duration(days: 10));
  final past = DateTime.now().subtract(const Duration(days: 1));

  group('Entitlement', () {
    test('free without grandfather: not pro, caps apply, no feature', () {
      const e = Entitlement(plan: Plan.free);
      expect(e.isPro, isFalse);
      expect(e.capsApply, isTrue);
      expect(e.can(ProFeature.excelExport), isFalse);
    });

    test('grandfathered free: pro-equivalent, caps do NOT apply', () {
      const e = Entitlement(plan: Plan.free, grandfathered: true);
      expect(e.isPro, isTrue);
      expect(e.capsApply, isFalse);
      expect(e.can(ProFeature.cloudBackup), isTrue);
    });

    test('active pro: pro, caps off, all features', () {
      final e = Entitlement(plan: Plan.pro, expiresAt: future);
      expect(e.isPro, isTrue);
      expect(e.capsApply, isFalse);
      for (final f in ProFeature.values) {
        expect(e.can(f), isTrue);
      }
    });

    test('expired pro: not pro, caps apply', () {
      final e = Entitlement(plan: Plan.pro, expiresAt: past);
      expect(e.isExpired, isTrue);
      expect(e.isPro, isFalse);
      expect(e.capsApply, isTrue);
    });

    test('active trial: pro-equivalent', () {
      final e = Entitlement(plan: Plan.proTrial, expiresAt: future);
      expect(e.isPro, isTrue);
      expect(e.can(ProFeature.voice), isTrue);
    });

    test('expired trial: not pro', () {
      final e = Entitlement(plan: Plan.proTrial, expiresAt: past);
      expect(e.isPro, isFalse);
      expect(e.capsApply, isTrue);
    });
  });

  group('resolveEntitlement priority', () {
    LicenseStateModel inactiveLicense() => const LicenseStateModel();
    LicenseStateModel activeLicense() => LicenseStateModel(
          manualEnabled: true,
          expiresAt: future,
        );

    test('active license wins over an active trial', () {
      final e = resolveEntitlement(
        license: activeLicense(),
        trialPlan: Plan.proTrial,
        trialExpiresAt: future,
        grandfathered: true,
      );
      expect(e.plan, Plan.pro);
    });

    test('active trial used when no active license', () {
      final e = resolveEntitlement(
        license: inactiveLicense(),
        trialPlan: Plan.proTrial,
        trialExpiresAt: future,
        grandfathered: false,
      );
      expect(e.plan, Plan.proTrial);
      expect(e.expiresAt, future);
    });

    test('expired trial falls back to Free', () {
      final e = resolveEntitlement(
        license: inactiveLicense(),
        trialPlan: Plan.proTrial,
        trialExpiresAt: past,
        grandfathered: false,
      );
      expect(e.plan, Plan.free);
      expect(e.isPro, isFalse);
    });

    test('no license, no trial, grandfathered → Free but pro-equivalent', () {
      final e = resolveEntitlement(
        license: inactiveLicense(),
        trialPlan: null,
        trialExpiresAt: null,
        grandfathered: true,
      );
      expect(e.plan, Plan.free);
      expect(e.grandfathered, isTrue);
      expect(e.isPro, isTrue);
    });

    test('nothing → plain Free', () {
      final e = resolveEntitlement(
        license: inactiveLicense(),
        trialPlan: null,
        trialExpiresAt: null,
        grandfathered: false,
      );
      expect(e.plan, Plan.free);
      expect(e.isPro, isFalse);
      expect(e.capsApply, isTrue);
    });
  });

  group('free limits', () {
    test('combined transaction cap holds its committed value', () {
      expect(kFreeMaxTransactions, 300);
    });
  });

  group('distributionChannelFromName', () {
    test('maps known names', () {
      expect(distributionChannelFromName('playTmConsumption'),
          DistributionChannel.playTmConsumption);
      expect(distributionChannelFromName('globalIap'),
          DistributionChannel.globalIap);
      expect(distributionChannelFromName('directTm'),
          DistributionChannel.directTm);
    });

    test('unknown/empty/null → directTm (safe default)', () {
      expect(distributionChannelFromName(null), DistributionChannel.directTm);
      expect(distributionChannelFromName(''), DistributionChannel.directTm);
      expect(distributionChannelFromName('nonsense'),
          DistributionChannel.directTm);
    });
  });
}

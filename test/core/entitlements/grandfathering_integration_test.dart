import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/entitlements/entitlement_engine.dart';
import 'package:toy_depderi/core/entitlements/first_launch_service.dart';
import 'package:toy_depderi/core/entitlements/free_limits.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart'
    show AbstractSecureStorage;
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

/// End-to-end correctness pass for grandfathering (P5.5): composes the REAL
/// [FirstLaunchService] heuristic with the REAL [resolveEntitlement] engine and
/// the Free-cap logic, verifying that a pre-monetization (populated) install is
/// exempt from caps and unlocks the currently-shipping Pro features, while a
/// fresh/empty install is not grandfathered (→ trial/Free path).
class _FakeStorage implements AbstractSecureStorage {
  final Map<String, String?> _data = {};
  @override
  Future<String?> read({required String key}) async => _data[key];
  @override
  Future<void> write({required String key, required String? value}) async =>
      _data[key] = value;
  @override
  Future<void> delete({required String key}) async => _data.remove(key);
}

/// Mirrors the production cap rule: blocked only when caps apply AND at/over the
/// limit.
bool canAdd(Entitlement e, int count, int limit) =>
    !e.capsApply || count < limit;

void main() {
  group('Grandfathering end-to-end', () {
    test('populated install → grandfathered → no caps + Pro features unlocked',
        () async {
      final storage = _FakeStorage();
      final firstLaunch = FirstLaunchService(storage);

      // Pre-monetization device already holds ledger data.
      final grandfathered = await firstLaunch.resolveGrandfathered(
        existingRecordCount: () async => 42,
      );
      expect(grandfathered, isTrue);

      // No license, no trial — only the grandfathered flag.
      final entitlement = resolveEntitlement(
        license: const LicenseStateModel(),
        trialPlan: null,
        trialExpiresAt: null,
        grandfathered: grandfathered,
      );

      // Pro-equivalent: caps do NOT apply even when way over the limits.
      expect(entitlement.isPro, isTrue);
      expect(entitlement.capsApply, isFalse);
      expect(canAdd(entitlement, 99999, kFreeMaxTransactions), isTrue);

      // Currently-shipping Pro features unlocked.
      expect(entitlement.can(ProFeature.excelExport), isTrue);
      expect(entitlement.can(ProFeature.cloudBackup), isTrue);
      expect(entitlement.can(ProFeature.iouSharing), isTrue);
      expect(entitlement.can(ProFeature.voice), isTrue);
      expect(entitlement.can(ProFeature.smartAdd), isTrue);
    });

    test('empty install → NOT grandfathered → caps apply, Pro features locked',
        () async {
      final storage = _FakeStorage();
      final firstLaunch = FirstLaunchService(storage);

      final grandfathered = await firstLaunch.resolveGrandfathered(
        existingRecordCount: () async => 0,
      );
      expect(grandfathered, isFalse);

      final entitlement = resolveEntitlement(
        license: const LicenseStateModel(),
        trialPlan: null,
        trialExpiresAt: null,
        grandfathered: grandfathered,
      );

      expect(entitlement.plan, Plan.free);
      expect(entitlement.isPro, isFalse);
      expect(entitlement.capsApply, isTrue);

      // At the limit, adding is blocked; below it, allowed (view is never blocked
      // — that is enforced at the UI layer, not here).
      expect(
          canAdd(entitlement, kFreeMaxTransactions, kFreeMaxTransactions),
          isFalse);
      expect(
          canAdd(entitlement, kFreeMaxTransactions - 1, kFreeMaxTransactions),
          isTrue);

      // Pro features locked for a fresh Free install.
      expect(entitlement.can(ProFeature.excelExport), isFalse);
      expect(entitlement.can(ProFeature.cloudBackup), isFalse);
    });

    test('grandfathered decision is frozen even if data is later deleted',
        () async {
      final storage = _FakeStorage();
      final firstLaunch = FirstLaunchService(storage);

      // First launch with data → grandfathered.
      expect(
        await firstLaunch.resolveGrandfathered(existingRecordCount: () async => 5),
        isTrue,
      );
      // Later the user deletes everything; the decision must NOT be recomputed.
      final later = await firstLaunch.resolveGrandfathered(
        existingRecordCount: () async => 0,
      );
      expect(later, isTrue);
    });

    test('active license takes precedence over grandfathering (plan = pro)',
        () async {
      final entitlement = resolveEntitlement(
        license: LicenseStateModel(
          manualEnabled: true,
          expiresAt: DateTime.now().add(const Duration(days: 365)),
        ),
        trialPlan: null,
        trialExpiresAt: null,
        grandfathered: true,
      );
      expect(entitlement.plan, Plan.pro);
      expect(entitlement.isPro, isTrue);
    });
  });
}

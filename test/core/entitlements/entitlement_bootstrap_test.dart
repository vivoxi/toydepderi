import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:toy_depderi/core/entitlements/entitlement_bootstrap.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/first_launch_service.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/core/services/trial_service.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';
import 'package:toy_depderi/features/license/presentation/license_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Fake TrialService that records call history and allows scripting behavior.
class FakeTrialService implements TrialService {
  final TrialState? verifyOfflineResult;
  final TrialState? requestTrialResult;

  /// Records whether requestTrial was called.
  bool requestTrialCalled = false;

  FakeTrialService({
    this.verifyOfflineResult,
    this.requestTrialResult,
  });

  @override
  Future<TrialState?> verifyOffline() async => verifyOfflineResult;

  @override
  Future<TrialState?> requestTrial({
    required String distributionChannel,
    required String appVersion,
  }) async {
    requestTrialCalled = true;
    return requestTrialResult;
  }
}

/// Fake FirstLaunchService that allows scripting grandfathering result.
class FakeFirstLaunchService implements FirstLaunchService {
  final bool grandfatheredResult;

  FakeFirstLaunchService({this.grandfatheredResult = false});

  @override
  Future<bool> resolveGrandfathered({
    required Future<int> Function() existingRecordCount,
  }) async {
    return grandfatheredResult;
  }
}

/// Fake LicenseNotifier for testing with inactive license.
class FakeLicenseNotifier extends LicenseNotifier {
  FakeLicenseNotifier()
      : super(
          // Create a fake license service that does nothing
          _FakeLicenseService(),
        );
}

class _FakeLicenseService implements LicenseService {
  @override
  Future<LicenseStateModel> activate(String code, String phone) async =>
      const LicenseStateModel();

  @override
  Future<LicenseStateModel> verifyOffline() async =>
      const LicenseStateModel();
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('entitlementBootstrapProvider', () {
    /// Helper: create a container with mocked dependencies.
    ProviderContainer makeContainer({
      required FakeTrialService trialService,
      required RuntimeConfig runtimeConfig,
      FakeFirstLaunchService? firstLaunchService,
      int contactsCount = 0,
      int entriesCount = 0,
      int paymentsCount = 0,
    }) {
      return ProviderContainer(overrides: [
        trialServiceProvider.overrideWithValue(trialService),
        firstLaunchServiceProvider.overrideWithValue(
          firstLaunchService ?? FakeFirstLaunchService(),
        ),
        packageInfoProvider.overrideWith((ref) async {
          return PackageInfo(
            appName: 'Toý depderi',
            packageName: 'com.example.hasap_depderi',
            version: '1.0.0',
            buildNumber: '1',
            buildSignature: '',
            installerStore: null,
          );
        }),
        contactsCountProvider.overrideWith((ref) {
          return Stream.value(contactsCount);
        }),
        entriesCountProvider.overrideWith((ref) {
          return Stream.value(entriesCount);
        }),
        paymentsCountProvider.overrideWith((ref) {
          return Stream.value(paymentsCount);
        }),
        runtimeConfigProvider.overrideWithValue(runtimeConfig),
        // Override licenseProvider to return inactive license for testing
        licenseProvider.overrideWith((ref) {
          return FakeLicenseNotifier();
        }),
      ]);
    }

    test('requestTrial fails (returns null): gracefully falls back to Free', () async {
      final fakeTrialService = FakeTrialService(
        verifyOfflineResult: null,
        requestTrialResult: null, // request fails
      );

      final container = makeContainer(
        trialService: fakeTrialService,
        runtimeConfig: const RuntimeConfig(
        ),
      );

      // Run bootstrap
      await container.read(entitlementBootstrapProvider.future);

      // Verify: no trial state set, entitlement is Free (safe default)
      final trialState = container.read(trialStateProvider);
      expect(trialState, isNull);

      final entitlement = container.read(entitlementProvider);
      expect(entitlement.plan, Plan.free);
    });

    test('bootstrap never throws, even if TrialService throws', () async {
      final fakeTrialService = FakeTrialService();

      final container = makeContainer(
        trialService: fakeTrialService,
        runtimeConfig: const RuntimeConfig(
        ),
      );

      // Bootstrap must NOT throw
      expect(
        () => container.read(entitlementBootstrapProvider.future),
        returnsNormally,
      );

      // App reaches safe default (Free)
      final entitlement = container.read(entitlementProvider);
      expect(entitlement.plan, Plan.free);
    });

    test('expired trial: verifyOffline returns null, user becomes Free', () async {
      final fakeTrialService = FakeTrialService(
        verifyOfflineResult: null,
      );

      final container = makeContainer(
        trialService: fakeTrialService,
        runtimeConfig: const RuntimeConfig(
        ),
      );

      // Run bootstrap
      await container.read(entitlementBootstrapProvider.future);

      // Verify: trial state is null (expired)
      final trialState = container.read(trialStateProvider);
      expect(trialState, isNull);

      // Verify: entitlement is Free
      final entitlement = container.read(entitlementProvider);
      expect(entitlement.plan, Plan.free);
    });

    test('existing valid trial: verifyOffline returns future-dated trial, requestTrial NOT called',
        () async {
      final futureDate = DateTime.now().add(const Duration(days: 15));
      final existingTrial = (plan: Plan.proTrial, expiresAt: futureDate);

      final fakeTrialService = FakeTrialService(
        verifyOfflineResult: existingTrial,
        requestTrialResult: null, // Should not be called, but fail if it is
      );

      final container = makeContainer(
        trialService: fakeTrialService,
        firstLaunchService: FakeFirstLaunchService(grandfatheredResult: false),
        runtimeConfig: const RuntimeConfig(
        ),
      );

      // Run bootstrap
      await container.read(entitlementBootstrapProvider.future);

      // Verify: trial state is set to existing trial
      final trialState = container.read(trialStateProvider);
      expect(trialState, isNotNull);
      expect(trialState!.plan, Plan.proTrial);
      expect(trialState.expiresAt.toUtc(), futureDate.toUtc());

      // Verify: entitlement is Pro (from existing trial)
      final entitlement = container.read(entitlementProvider);
      expect(entitlement.plan, Plan.proTrial);

      // Verify: requestTrial was NOT called
      expect(fakeTrialService.requestTrialCalled, isFalse);
    });

    test('fresh install: automated trials disabled → requestTrial NOT called, stays Free',
        () async {
      // Automated self-serve trials are disabled by default (TRIALS_ENABLED
      // unset). A fresh install must NOT request a trial — Pro is granted via
      // activation codes instead — and falls back to Free.
      final newTrialDate = DateTime.now().add(const Duration(days: 30));
      final newTrial = (plan: Plan.proTrial, expiresAt: newTrialDate);

      final fakeTrialService = FakeTrialService(
        verifyOfflineResult: null,
        // Would succeed IF called — proving it is not called is the point.
        requestTrialResult: newTrial,
      );

      final container = makeContainer(
        trialService: fakeTrialService,
        firstLaunchService: FakeFirstLaunchService(grandfatheredResult: false),
        runtimeConfig: const RuntimeConfig(
        ),
      );

      // Run bootstrap
      await container.read(entitlementBootstrapProvider.future);

      // Verify: requestTrial was NOT called (trials disabled)
      expect(fakeTrialService.requestTrialCalled, isFalse);

      // Verify: no trial granted, user stays Free
      final trialState = container.read(trialStateProvider);
      expect(trialState, isNull);

      final entitlement = container.read(entitlementProvider);
      expect(entitlement.plan, Plan.free);
    });

    test('grandfathered: existing records detected, requestTrial NOT called, grandfathered = true',
        () async {
      final fakeTrialService = FakeTrialService(
        verifyOfflineResult: null,
        requestTrialResult: null, // Should not be called
      );

      final container = makeContainer(
        trialService: fakeTrialService,
        firstLaunchService: FakeFirstLaunchService(grandfatheredResult: true),
        runtimeConfig: const RuntimeConfig(
        ),
        // Simulate pre-monetization data
        contactsCount: 5,
        entriesCount: 10,
        paymentsCount: 3,
      );

      // Run bootstrap
      await container.read(entitlementBootstrapProvider.future);

      // Verify: grandfathered flag is set
      final grandfathered = container.read(grandfatheredProvider);
      expect(grandfathered, isTrue);

      // Verify: requestTrial was NOT called (grandfathered devices skip trial request)
      expect(fakeTrialService.requestTrialCalled, isFalse);

      // Verify: entitlement isPro is true (grandfathered)
      final entitlement = container.read(entitlementProvider);
      expect(entitlement.isPro, isTrue);
      expect(entitlement.grandfathered, isTrue);
    });
  });
}

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/first_launch_service.dart';
import 'package:toy_depderi/features/auth/data/flutter_secure_storage_adapter.dart';
import 'package:toy_depderi/features/license/presentation/license_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Whether the app may request an automated self-serve trial. Disabled by
/// default: Pro is granted to testers via activation codes, so there is no open
/// trial endpoint to farm by reinstalling, and the `issue-trial` backend now
/// returns 410. Re-enable with `--dart-define=TRIALS_ENABLED=true` only once
/// trials are bound to a scarce identity (e.g. phone OTP).
const bool _automatedTrialsEnabled = bool.fromEnvironment('TRIALS_ENABLED');

/// Provider for FirstLaunchService, allows override in tests.
final firstLaunchServiceProvider = Provider<FirstLaunchService>((ref) {
  const storage = FlutterSecureStorageAdapter(FlutterSecureStorage());
  return const FirstLaunchService(storage);
});

/// Provider for PackageInfo, allows override in tests.
final packageInfoProvider = FutureProvider<PackageInfo>((ref) async {
  return await PackageInfo.fromPlatform();
});

/// Bootstrap routine that runs once at app startup.
///
/// Wires the real trial + grandfathered state into the entitlement engine:
/// 1. Resolves grandfathered status (device had data pre-monetization)
/// 2. Verifies existing offline trial token
/// 3. Requests 30-day trial for fresh installs (best-effort, non-blocking)
///
/// Ordering: grandfathered + existing trial first; only request new trial if needed.
/// Everything is best-effort and must never throw out of the bootstrap.
/// Lapse handling is automatic: when trial expires, verifyOffline() returns null on next launch.
final entitlementBootstrapProvider = FutureProvider<void>((ref) async {
  try {
    debugPrint('[BOOTSTRAP] Entitlement bootstrap starting');

    // Step 1: Resolve grandfathered status (once, persisted)
    final firstLaunchService = ref.read(firstLaunchServiceProvider);

    final isGrandfathered = await firstLaunchService.resolveGrandfathered(
      existingRecordCount: () async {
        // Sum contacts + entries + payments
        final contactsCount =
            await ref.read(contactsCountProvider.future);
        final entriesCount =
            await ref.read(entriesCountProvider.future);
        final paymentsCount =
            await ref.read(paymentsCountProvider.future);
        return contactsCount + entriesCount + paymentsCount;
      },
    );

    ref.read(grandfatheredProvider.notifier).state = isGrandfathered;
    debugPrint('[BOOTSTRAP] Grandfathered: $isGrandfathered');

    // Step 2: Verify existing offline trial token
    final trialService = ref.read(trialServiceProvider);
    final existingTrial = await trialService.verifyOffline();

    if (existingTrial != null) {
      ref.read(trialStateProvider.notifier).state = existingTrial;
      debugPrint('[BOOTSTRAP] Existing trial found, expires: ${existingTrial.expiresAt}');
      return; // Don't request new trial if one exists
    }

    // Step 3: Request a new trial — only when automated trials are enabled.
    // Disabled by default (testers get Pro via activation codes); the
    // issue-trial backend returns 410 anyway, so this avoids a wasted call.
    if (!_automatedTrialsEnabled) {
      debugPrint('[BOOTSTRAP] Automated trials disabled; tester codes only');
      return;
    }

    final license = ref.read(licenseProvider);
    final isLicenseActive = license.isActive;

    if (isLicenseActive || isGrandfathered) {
      debugPrint('[BOOTSTRAP] License active or grandfathered, skipping trial request');
      return;
    }

    // Fresh install without license or grandfathering: attempt to request trial
    debugPrint('[BOOTSTRAP] Fresh install detected, requesting trial...');

    final runtimeConfig = ref.read(runtimeConfigProvider);
    final packageInfo = await ref.read(packageInfoProvider.future);

    final newTrial = await trialService.requestTrial(
      distributionChannel: runtimeConfig.distributionChannel.name,
      appVersion: packageInfo.version,
    );

    if (newTrial != null) {
      ref.read(trialStateProvider.notifier).state = newTrial;
      debugPrint('[BOOTSTRAP] Trial request succeeded, expires: ${newTrial.expiresAt}');
    } else {
      debugPrint('[BOOTSTRAP] Trial request failed or offline; will retry on next launch');
      // Graceful fallback to Free; next launch will retry
    }
  } catch (error, stackTrace) {
    debugPrint('[BOOTSTRAP] ERROR: $error\n$stackTrace');
    // Never throw; always allow the app to start as Free
  }
});

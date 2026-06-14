import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';

/// Abstract service for managing Pro trial tokens.
///
/// Trials are 30-day device-bound Pro activations, issued server-side via
/// the 'issue-trial' Edge Function and verified offline via RS256 JWT signature
/// and device-id binding.
abstract class TrialService {
  /// Requests a new trial from the server (or idempotent if already issued),
  /// stores the signed token securely, and returns the verified trial state.
  ///
  /// Returns null if the request failed (network error, already-issued-on-another-device,
  /// quota exceeded, etc.). The app gracefully falls back to Free.
  Future<TrialState?> requestTrial({
    required String distributionChannel,
    required String appVersion,
  });

  /// Offline-verifies the stored trial token without network.
  ///
  /// Returns null if there is no valid, unexpired, device-matching trial token.
  /// This includes the cases: no token stored, signature invalid, device-id mismatch,
  /// plan is not 'pro_trial', trial flag is false, or token is expired.
  Future<TrialState?> verifyOffline();
}

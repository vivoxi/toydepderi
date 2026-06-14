import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/services/trial_service.dart';

/// Debug/mock trial service: no network, in-memory configuration.
class TrialServiceMock implements TrialService {
  /// The trial state to return. null means no trial is available.
  final TrialState? _trialState;

  /// Creates a mock with an active trial expiring in [daysFromNow] days.
  /// If [daysFromNow] is negative, the trial is already expired (for testing lapse).
  TrialServiceMock({int daysFromNow = 30})
      : _trialState = daysFromNow > 0
            ? (
                plan: Plan.proTrial,
                expiresAt: DateTime.now().add(Duration(days: daysFromNow))
              )
            : null;

  /// Creates a mock with an explicit trial state (or none if null).
  TrialServiceMock.withState(this._trialState);

  @override
  Future<TrialState?> requestTrial({
    required String distributionChannel,
    required String appVersion,
  }) async {
    // In debug mode, always return the configured trial state.
    // Real behavior is idempotent, so this is acceptable.
    return _trialState;
  }

  @override
  Future<TrialState?> verifyOffline() async {
    // In debug mode, return the configured trial state.
    return _trialState;
  }
}

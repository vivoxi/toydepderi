import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

/// Development/debug implementation — no network, no storage.
/// "DEMO" activates all features; any other code throws [InvalidActivationCodeException].
class LicenseServiceMock implements LicenseService {
  static final LicenseStateModel _activeMock = LicenseStateModel(
    manualEnabled: true,
    voiceEnabled: true,
    expiresAt: DateTime.now().add(const Duration(days: 3650)),
    lastVerifiedAt: DateTime.now(),
    deviceId: 'debug-device',
  );

  @override
  Future<LicenseStateModel> activate(String code, String phone) async {
    if (code.trim().toUpperCase() == 'DEMO') {
      return _activeMock;
    }
    throw const InvalidActivationCodeException();
  }

  @override
  Future<LicenseStateModel> verifyOffline() async {
    // In debug mode, always report an active license.
    return _activeMock;
  }
}

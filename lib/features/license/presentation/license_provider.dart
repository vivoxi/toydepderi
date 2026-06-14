import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

class LicenseNotifier extends StateNotifier<LicenseStateModel> {
  final LicenseService _service;

  LicenseNotifier(this._service) : super(const LicenseStateModel()) {
    _verifyOnStartup();
  }

  Future<void> _verifyOnStartup() async {
    try {
      final model = await _service.verifyOffline();
      state = model;
    } catch (e) {
      // No valid license — keep default inactive state
      debugPrint('LicenseNotifier: offline verify failed: $e');
    }
  }

  /// Called after successful activation from [LicenseScreen].
  void setLicenseState(LicenseStateModel model) => state = model;
}

final licenseProvider =
    StateNotifierProvider<LicenseNotifier, LicenseStateModel>((ref) {
  return LicenseNotifier(ref.watch(licenseServiceProvider));
});

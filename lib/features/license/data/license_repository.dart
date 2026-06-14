import 'package:toy_depderi/features/license/domain/license_state_model.dart';

abstract class LicenseRepository {
  Future<void> saveLicenseState(LicenseStateModel model);
  Future<LicenseStateModel?> getLicenseState();
}

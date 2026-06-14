import 'package:drift/drift.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/license/data/license_repository.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

part 'license_dao.g.dart';

@DriftAccessor(tables: [LicenseState])
class LicenseDaoImpl extends DatabaseAccessor<AppDatabase>
    with _$LicenseDaoImplMixin
    implements LicenseRepository {
  LicenseDaoImpl(super.db);

  @override
  Future<LicenseStateModel?> getLicenseState() async {
    final row =
        await (select(licenseState)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) return null;
    return LicenseStateModel(
      manualEnabled: row.manualEnabled,
      voiceEnabled: row.voiceEnabled,
      expiresAt: row.expiresAt,
      lastVerifiedAt: row.lastVerifiedAt,
      deviceId: row.deviceId,
      tokenHash: row.tokenHash,
    );
  }

  @override
  Future<void> saveLicenseState(LicenseStateModel model) async {
    await into(licenseState).insertOnConflictUpdate(
      LicenseStateCompanion(
        id: const Value(1),
        manualEnabled: Value(model.manualEnabled),
        voiceEnabled: Value(model.voiceEnabled),
        expiresAt: Value(model.expiresAt),
        lastVerifiedAt: Value(model.lastVerifiedAt),
        deviceId: Value(model.deviceId),
        tokenHash: Value(model.tokenHash),
      ),
    );
  }
}

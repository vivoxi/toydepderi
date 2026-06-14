import 'package:freezed_annotation/freezed_annotation.dart';

part 'license_state_model.freezed.dart';

@freezed
class LicenseStateModel with _$LicenseStateModel {
  const factory LicenseStateModel({
    @Default(false) bool manualEnabled,
    @Default(false) bool voiceEnabled,
    DateTime? expiresAt,
    DateTime? lastVerifiedAt,
    String? deviceId,
    String? tokenHash,
  }) = _LicenseStateModel;

  const LicenseStateModel._();

  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());
  bool get isActive => manualEnabled && !isExpired;
}

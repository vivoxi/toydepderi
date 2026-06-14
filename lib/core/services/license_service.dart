import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:toy_depderi/core/services/license_exceptions.dart';
import 'package:toy_depderi/core/services/license_token.dart';
import 'package:toy_depderi/features/license/domain/license_state_model.dart';

export 'license_exceptions.dart';
export 'license_token.dart';

/// Abstract contract for license activation and offline verification.
abstract class LicenseService {
  /// Activates a license with the given [code], bound to [phone].
  /// The phone number (unverified) is the reinstall-stable binding/recovery key:
  /// re-activating with the same code + phone restores the same license with its
  /// remaining days. Stores the resulting token and returns the active
  /// [LicenseStateModel]. Throws [InvalidActivationCodeException] for bad codes.
  Future<LicenseStateModel> activate(String code, String phone);

  /// Runs the 6-step offline verification algorithm.
  /// Returns [LicenseStateModel] on success; throws a [License*Exception] on failure.
  Future<LicenseStateModel> verifyOffline();
}

// ── Pure functions used in tests and by implementations ──────────────────────

/// Verifies a [LicenseToken] against the provided [deviceId].
/// Throws [LicenseExpiredException] or [LicenseDeviceMismatchException] on failure.
LicenseStateModel verifyOfflineFromToken(
  LicenseToken token, {
  required String deviceId,
}) {
  if (token.expiresAt.isBefore(DateTime.now())) {
    throw const LicenseExpiredException();
  }
  if (token.deviceId != deviceId) {
    throw const LicenseDeviceMismatchException();
  }
  return LicenseStateModel(
    manualEnabled: token.manualEnabled,
    voiceEnabled: token.voiceEnabled,
    expiresAt: token.expiresAt,
    lastVerifiedAt: DateTime.now(),
    deviceId: token.deviceId,
  );
}

/// Same as [verifyOfflineFromToken] but first checks the token hash against
/// [storedHash] to detect tampering.
/// Throws [LicenseTamperedTokenException] if the hash does not match.
LicenseStateModel verifyOfflineFromTokenWithStoredHash(
  LicenseToken token, {
  required String storedHash,
}) {
  final computedHash =
      sha256.convert(utf8.encode(jsonEncode(token.toMap()))).toString();
  if (computedHash != storedHash) {
    throw const LicenseTamperedTokenException();
  }
  return verifyOfflineFromToken(token, deviceId: token.deviceId);
}

/// Computes the canonical SHA-256 hash of a [LicenseToken].
String hashToken(LicenseToken token) {
  return sha256.convert(utf8.encode(jsonEncode(token.toMap()))).toString();
}

String hashRawToken(String rawToken) {
  return sha256.convert(utf8.encode(rawToken)).toString();
}

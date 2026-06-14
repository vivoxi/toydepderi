import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:toy_depderi/core/services/license_exceptions.dart';

/// Represents the claims inside the signed license JWT stored in secure storage.
class LicenseToken {
  final bool manualEnabled;
  final bool voiceEnabled;
  final DateTime expiresAt;
  final String deviceId;
  final DateTime issuedAt;
  final String plan;
  final bool trial;

  const LicenseToken({
    required this.manualEnabled,
    required this.voiceEnabled,
    required this.expiresAt,
    required this.deviceId,
    required this.issuedAt,
    this.plan = 'pro',
    this.trial = false,
  });

  /// Produces the canonical map used for hashing and JSON serialisation.
  /// Key order is fixed (alphabetical) so the hash is deterministic.
  Map<String, dynamic> toMap() => {
        'device_id': deviceId,
        'expires_at': expiresAt.toUtc().toIso8601String(),
        'issued_at': issuedAt.toUtc().toIso8601String(),
        'manual_enabled': manualEnabled,
        'plan': plan,
        'trial': trial,
        'voice_enabled': voiceEnabled,
      };

  factory LicenseToken.fromMap(Map<String, dynamic> map) => LicenseToken(
        manualEnabled: map['manual_enabled'] as bool,
        voiceEnabled: map['voice_enabled'] as bool,
        expiresAt: DateTime.parse(map['expires_at'] as String),
        deviceId: map['device_id'] as String,
        issuedAt: DateTime.parse(map['issued_at'] as String),
        plan: map['plan'] as String? ?? 'pro',
        trial: map['trial'] as bool? ?? false,
      );

  LicenseToken copyWith({
    bool? manualEnabled,
    bool? voiceEnabled,
    DateTime? expiresAt,
    String? deviceId,
    DateTime? issuedAt,
    String? plan,
    bool? trial,
  }) =>
      LicenseToken(
        manualEnabled: manualEnabled ?? this.manualEnabled,
        voiceEnabled: voiceEnabled ?? this.voiceEnabled,
        expiresAt: expiresAt ?? this.expiresAt,
        deviceId: deviceId ?? this.deviceId,
        issuedAt: issuedAt ?? this.issuedAt,
        plan: plan ?? this.plan,
        trial: trial ?? this.trial,
      );
}

LicenseToken verifySignedLicenseToken(
  String rawToken, {
  required String publicKeyPem,
}) {
  try {
    final jwt = JWT.verify(
      rawToken,
      RSAPublicKey(publicKeyPem),
      checkExpiresIn: false,
    );
    final payload = jwt.payload as Map<String, dynamic>;
    return LicenseToken.fromMap(payload);
  } catch (_) {
    throw const LicenseTamperedTokenException();
  }
}

String? licensePublicKeyPemFromEnvironment() {
  const encoded = String.fromEnvironment('LICENSE_PUBLIC_KEY_BASE64');
  if (encoded.isEmpty) {
    return null;
  }
  try {
    return utf8.decode(base64.decode(encoded));
  } catch (_) {
    throw const LicenseTamperedTokenException();
  }
}

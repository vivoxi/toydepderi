import 'dart:convert';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/services/license_service.dart';

const _testPrivateKey = '''-----BEGIN PRIVATE KEY-----
MIIEvwIBADANBgkqhkiG9w0BAQEFAASCBKkwggSlAgEAAoIBAQC7VJTUt9Us8cKj
MzEfYyjiWA4R4/M2bS1GB4t7NXp98C3SC6dVMvDuictGeurT8jNbvJZHtCSuYEvu
NMoSfm76oqFvAp8Gy0iz5sxjZmSnXyCdPEovGhLa0VzMaQ8s+CLOyS56YyCFGeJZ
qgtzJ6GR3eqoYSW9b9UMvkBpZODSctWSNGj3P7jRFDO5VoTwCQAWbFnOjDfH5Ulg
p2PKSQnSJP3AJLQNFNe7br1XbrhV//eO+t51mIpGSDCUv3E0DDFcWDTH9cXDTTlR
ZVEiR2BwpZOOkE/Z0/BVnhZYL71oZV34bKfWjQIt6V/isSMahdsAASACp4ZTGtwi
VuNd9tybAgMBAAECggEBAKTmjaS6tkK8BlPXClTQ2vpz/N6uxDeS35mXpqasqskV
laAidgg/sWqpjXDbXr93otIMLlWsM+X0CqMDgSXKejLS2jx4GDjI1ZTXg++0AMJ8
sJ74pWzVDOfmCEQ/7wXs3+cbnXhKriO8Z036q92Qc1+N87SI38nkGa0ABH9CN83H
mQqt4fB7UdHzuIRe/me2PGhIq5ZBzj6h3BpoPGzEP+x3l9YmK8t/1cN0pqI+dQwY
dgfGjackLu/2qH80MCF7IyQaseZUOJyKrCLtSD/Iixv/hzDEUPfOCjFDgTpzf3cw
ta8+oE4wHCo1iI1/4TlPkwmXx4qSXtmw4aQPz7IDQvECgYEA8KNThCO2gsC2I9PQ
DM/8Cw0O983WCDY+oi+7JPiNAJwv5DYBqEZB1QYdj06YD16XlC/HAZMsMku1na2T
N0driwenQQWzoev3g2S7gRDoS/FCJSI3jJ+kjgtaA7Qmzlgk1TxODN+G1H91HW7t
0l7VnL27IWyYo2qRRK3jzxqUiPUCgYEAx0oQs2reBQGMVZnApD1jeq7n4MvNLcPv
t8b/eU9iUv6Y4Mj0Suo/AU8lYZXm8ubbqAlwz2VSVunD2tOplHyMUrtCtObAfVDU
AhCndKaA9gApgfb3xw1IKbuQ1u4IF1FJl3VtumfQn//LiH1B3rXhcdyo3/vIttEk
48RakUKClU8CgYEAzV7W3COOlDDcQd935DdtKBFRAPRPAlspQUnzMi5eSHMD/ISL
DY5IiQHbIH83D4bvXq0X7qQoSBSNP7Dvv3HYuqMhf0DaegrlBuJllFVVq9qPVRnK
xt1Il2HgxOBvbhOT+9in1BzA+YJ99UzC85O0Qz06A+CmtHEy4aZ2kj5hHjECgYEA
mNS4+A8Fkss8Js1RieK2LniBxMgmYml3pfVLKGnzmng7H2+cwPLhPIzIuwytXywh
2bzbsYEfYx3EoEVgMEpPhoarQnYPukrJO4gwE2o5Te6T5mJSZGlQJQj9q4ZB2Dfz
et6INsK0oG8XVGXSpQvQh3RUYekCZQkBBFcpqWpbIEsCgYAnM3DQf3FJoSnXaMhr
VBIovic5l0xFkEHskAjFTevO86Fsz1C2aSeRKSqGFoOQ0tmJzBEs1R6KqnHInicD
TQrKhArgLXX4v3CddjfTRJkFWDbE/CkvKZNOrcf1nhaGCPspRJj2KUkj1Fhl9Cnc
dn/RsYEONbwQSjIfMPkvxF+8HQ==
-----END PRIVATE KEY-----''';

const _testPublicKey = '''-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAu1SU1LfVLPHCozMxH2Mo
4lgOEePzNm0tRgeLezV6ffAt0gunVTLw7onLRnrq0/IzW7yWR7QkrmBL7jTKEn5u
+qKhbwKfBstIs+bMY2Zkp18gnTxKLxoS2tFczGkPLPgizskuemMghRniWaoLcyeh
kd3qqGElvW/VDL5AaWTg0nLVkjRo9z+40RQzuVaE8AkAFmxZzow3x+VJYKdjykkJ
0iT9wCS0DRTXu269V264Vf/3jvredZiKRkgwlL9xNAwxXFg0x/XFw005UWVRIkdg
cKWTjpBP2dPwVZ4WWC+9aGVd+Gyn1o0CLelf4rEjGoXbAAEgAqeGUxrcIlbjXfbc
mwIDAQAB
-----END PUBLIC KEY-----''';

LicenseToken _makeToken({
  bool manualEnabled = true,
  bool voiceEnabled = false,
  DateTime? expiresAt,
  String deviceId = 'test-device',
  String plan = 'pro',
  bool trial = false,
}) {
  return LicenseToken(
    manualEnabled: manualEnabled,
    voiceEnabled: voiceEnabled,
    expiresAt: expiresAt ?? DateTime.now().add(const Duration(days: 365)),
    deviceId: deviceId,
    issuedAt: DateTime.now(),
    plan: plan,
    trial: trial,
  );
}

String _hashOf(LicenseToken token) {
  return sha256.convert(utf8.encode(jsonEncode(token.toMap()))).toString();
}

String _signToken(LicenseToken token) {
  final jwt = JWT(token.toMap());
  return jwt.sign(RSAPrivateKey(_testPrivateKey),
      algorithm: JWTAlgorithm.RS256);
}

void main() {
  group('LicenseService.verifyOffline', () {
    test('valid token → returns correct LicenseStateModel', () {
      final token = _makeToken(
          manualEnabled: true,
          voiceEnabled: false,
          expiresAt: DateTime.now().add(const Duration(days: 30)));
      final result = verifyOfflineFromToken(token, deviceId: 'test-device');
      expect(result.manualEnabled, isTrue);
      expect(result.voiceEnabled, isFalse);
    });

    test('expired token → throws LicenseExpiredException', () {
      final token = _makeToken(
          expiresAt: DateTime.now().subtract(const Duration(days: 1)));
      expect(() => verifyOfflineFromToken(token, deviceId: 'test-device'),
          throwsA(isA<LicenseExpiredException>()));
    });

    test('device ID mismatch → throws LicenseDeviceMismatchException', () {
      final token = _makeToken(deviceId: 'other-device');
      expect(() => verifyOfflineFromToken(token, deviceId: 'my-device'),
          throwsA(isA<LicenseDeviceMismatchException>()));
    });

    test(
        'tampered token (hash mismatch) → throws LicenseTamperedTokenException',
        () {
      final token = _makeToken();
      final tampered = token.copyWith(manualEnabled: false);
      // hash was computed against original token — mismatch expected
      expect(
          () => verifyOfflineFromTokenWithStoredHash(tampered,
              storedHash: _hashOf(token)),
          throwsA(isA<LicenseTamperedTokenException>()));
    });

    test('signed token verifies with public key', () {
      final token = _makeToken(voiceEnabled: true);
      final signed = _signToken(token);

      final result = verifySignedLicenseToken(
        signed,
        publicKeyPem: _testPublicKey,
      );

      expect(result.manualEnabled, isTrue);
      expect(result.voiceEnabled, isTrue);
      expect(result.deviceId, 'test-device');
    });

    test('signed token rejects payload tampering', () {
      final token = _makeToken();
      final signed = _signToken(token);
      final parts = signed.split('.');
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;
      payload['voice_enabled'] = true;
      parts[1] = base64Url
          .encode(utf8.encode(jsonEncode(payload)))
          .replaceAll('=', '');
      final tampered = parts.join('.');

      expect(
        () => verifySignedLicenseToken(tampered, publicKeyPem: _testPublicKey),
        throwsA(isA<LicenseTamperedTokenException>()),
      );
    });

    test('legacy token map without plan/trial parses with defaults', () {
      final legacyMap = {
        'manual_enabled': true,
        'voice_enabled': false,
        'expires_at': DateTime.now().add(const Duration(days: 30)).toUtc().toIso8601String(),
        'device_id': 'test-device',
        'issued_at': DateTime.now().toUtc().toIso8601String(),
      };

      final token = LicenseToken.fromMap(legacyMap);

      expect(token.plan, 'pro');
      expect(token.trial, isFalse);
      expect(token.manualEnabled, isTrue);
      expect(token.voiceEnabled, isFalse);
      expect(token.deviceId, 'test-device');
    });

    test('trial token map with plan and trial parses correctly', () {
      final trialMap = {
        'manual_enabled': true,
        'voice_enabled': true,
        'expires_at': DateTime.now().add(const Duration(days: 30)).toUtc().toIso8601String(),
        'device_id': 'test-device',
        'issued_at': DateTime.now().toUtc().toIso8601String(),
        'plan': 'pro_trial',
        'trial': true,
      };

      final token = LicenseToken.fromMap(trialMap);

      expect(token.plan, 'pro_trial');
      expect(token.trial, isTrue);
      expect(token.voiceEnabled, isTrue);
    });

    test('toMap round-trip preserves plan and trial', () {
      final token = _makeToken(plan: 'pro_trial', trial: true, voiceEnabled: true);
      final map = token.toMap();
      final roundTripped = LicenseToken.fromMap(map);

      expect(roundTripped.plan, 'pro_trial');
      expect(roundTripped.trial, isTrue);
      expect(roundTripped.voiceEnabled, isTrue);
      expect(roundTripped.manualEnabled, token.manualEnabled);
    });

    test('copyWith preserves plan and trial', () {
      final token = _makeToken(plan: 'pro_trial', trial: true);
      final copied = token.copyWith(voiceEnabled: true);

      expect(copied.plan, 'pro_trial');
      expect(copied.trial, isTrue);
      expect(copied.voiceEnabled, isTrue);
    });

    test('signed trial token verifies with plan and trial claims', () {
      final token = _makeToken(
        plan: 'pro_trial',
        trial: true,
        voiceEnabled: true,
      );
      final signed = _signToken(token);

      final result = verifySignedLicenseToken(
        signed,
        publicKeyPem: _testPublicKey,
      );

      expect(result.plan, 'pro_trial');
      expect(result.trial, isTrue);
      expect(result.voiceEnabled, isTrue);
    });
  });
}

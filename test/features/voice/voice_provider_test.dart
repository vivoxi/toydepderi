import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/core/services/voice_recorder_service.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';
import 'package:record/record.dart';

// ── Test doubles ──────────────────────────────────────────────────────────────

class _FakeRecorder implements AbstractAudioRecorder {
  @override
  Future<void> start(RecordConfig config, {required String path}) async {}
  @override
  Future<String?> stop() async => '/tmp/test.m4a';
  @override
  Future<void> dispose() async {}
  @override
  Stream<Amplitude> onAmplitudeChanged({required Duration interval}) =>
      const Stream.empty();
}

class _GrantedPermission implements PermissionChecker {
  @override
  Future<bool> requestMicrophonePermission() async => true;
}

class _StubParseService implements VoiceParseService {
  @override
  Future<ParsedVoiceEntry> parse(
      String audioFilePath, String licenseToken, String deviceId) async {
    return const ParsedVoiceEntry(
        entryType: 'receivable', amount: 0, currency: 'TMT', rate: 20);
  }

  @override
  Future<ParsedVoiceEntry> parseText(
      String text, String licenseToken, String deviceId) async {
    return const ParsedVoiceEntry(
        entryType: 'receivable', amount: 0, currency: 'TMT', rate: 20);
  }
}

class _StubTokenProvider implements LicenseTokenProvider {
  @override
  Future<String> token() async => 'test-token';

  @override
  Future<String> deviceId() async => 'test-device';
}

// ── Helpers ───────────────────────────────────────────────────────────────────

Contact _contact(String name) => Contact(
      id: name.toLowerCase().replaceAll(' ', '-'),
      name: name,
      type: ContactType.customer,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

VoiceNotifier _buildNotifier() => VoiceNotifier(
      recorder: VoiceRecorderService(
        recorder: _FakeRecorder(),
        permission: _GrantedPermission(),
      ),
      parser: _StubParseService(),
      tokenProvider: _StubTokenProvider(),
    );

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  group('VoiceNotifier.resolveContact', () {
    late VoiceNotifier notifier;
    setUp(() => notifier = _buildNotifier());

    test(
        '1 — returns contact when parsedName is a forward substring of contact.name',
        () {
      final c = _contact('Myrat Gurbanow');
      // "myrat gurbanow".contains("myrat") == true
      expect(notifier.resolveContact('Myrat', [c]), equals(c));
    });

    test('2 — match is case-insensitive', () {
      final c = _contact('Myrat Gurbanow');
      expect(notifier.resolveContact('myrat gurbanow', [c]), equals(c));
    });

    test('3 — returns null when no contacts match', () {
      expect(notifier.resolveContact('Myrat', [_contact('Ali')]), isNull);
    });

    test('4 — returns null when multiple contacts match (ambiguous)', () {
      final cs = [_contact('Myrat Gurbanow'), _contact('Myrat Annow')];
      expect(notifier.resolveContact('Myrat', cs), isNull);
    });

    test('5 — returns null when parsedName is null', () {
      expect(notifier.resolveContact(null, [_contact('Myrat')]), isNull);
    });

    test('6 — returns null when parsedName is whitespace-only', () {
      expect(notifier.resolveContact('   ', [_contact('Myrat')]), isNull);
    });

    test('7 — returns null when parsedName is empty string', () {
      expect(notifier.resolveContact('', [_contact('Myrat')]), isNull);
    });

    test(
        '8 — returns null when contact.name has fewer than 3 chars (reverse direction skipped)',
        () {
      // "Al" has 2 chars → reverse direction skipped
      // Forward: "al".contains("alataw söwda") == false → no match
      expect(notifier.resolveContact('Alataw söwda', [_contact('Al')]), isNull);
    });

    test(
        '9 — returns contact via reverse direction when contact.name (≥3 chars) is a substring of parsedName',
        () {
      final c = _contact('Myrat');
      // "myrat" (5 chars ≥ 3). "myrat gurbanow söwda".contains("myrat") == true
      expect(notifier.resolveContact('Myrat Gurbanow söwda', [c]), equals(c));
    });
  });
}

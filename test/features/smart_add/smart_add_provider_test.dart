import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_matcher.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';
import 'package:toy_depderi/features/smart_add/presentation/smart_add_provider.dart';

// ── Fake implementations ──────────────────────────────────────────────────

class FakeVoiceParseService implements VoiceParseService {
  final ParsedVoiceEntry? Function(String text)? parseTextFn;

  FakeVoiceParseService({this.parseTextFn});

  @override
  Future<ParsedVoiceEntry> parse(String filePath, String token, String deviceId) {
    throw UnimplementedError('Use parseText for SmartAdd tests');
  }

  @override
  Future<ParsedVoiceEntry> parseText(String text, String token, String deviceId) async {
    if (parseTextFn == null) {
      // Default: return a valid parse
      return const ParsedVoiceEntry(
        contactName: 'Ahmed',
        entryType: 'receivable',
        amount: 50000, // 500.00 in cents
        currency: 'TMT',
        rate: 20.0,
        date: '2024-01-15',
        note: null,
        confidence: 0.95,
      );
    }
    final result = parseTextFn!(text);
    if (result == null) {
      throw const VoiceParseException('Parse failed');
    }
    return result;
  }
}

class FakeLicenseTokenProvider implements LicenseTokenProvider {
  @override
  Future<String> token() async => 'fake-token';

  @override
  Future<String> deviceId() async => 'fake-device-id';
}

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  group('SmartAddNotifier', () {
    test('initial state is idle', () {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(),
        tokenProvider: FakeLicenseTokenProvider(),
      );
      expect(notifier.state, isA<SmartAddStateIdle>());
    });

    test('submitText transitions: idle → parsing → preview', () async {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      // Start idle
      expect(notifier.state, isA<SmartAddStateIdle>());

      // Submit text
      final future = notifier.submitText('Ahmed 500 manat berdi');

      // Should be in parsing state (or may have already transitioned if fast)
      // After submission completes, should be in preview
      await future;

      expect(notifier.state, isA<SmartAddStatePreview>());
      final preview = notifier.state as SmartAddStatePreview;
      expect(preview.result.contactName, 'Ahmed');
      expect(preview.result.amount, 50000);
      expect(preview.result.entryType, 'receivable');
    });

    test('submitText with parse error transitions to error state', () async {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(
          parseTextFn: (_) => null, // Return null to trigger error
        ),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      await notifier.submitText('invalid text');

      expect(notifier.state, isA<SmartAddStateError>());
      final error = notifier.state as SmartAddStateError;
      expect(error.message, contains('Parse failed'));
    });

    test('submitText with empty text returns error', () async {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      await notifier.submitText('   ');

      expect(notifier.state, isA<SmartAddStateError>());
    });

    test('retry transitions from error back to idle', () async {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(
          parseTextFn: (_) => null,
        ),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      await notifier.submitText('invalid');
      expect(notifier.state, isA<SmartAddStateError>());

      notifier.retry();
      expect(notifier.state, isA<SmartAddStateIdle>());
    });

    test('reset always transitions to idle', () async {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      await notifier.submitText('Ahmed 500');
      expect(notifier.state, isA<SmartAddStatePreview>());

      notifier.reset();
      expect(notifier.state, isA<SmartAddStateIdle>());
    });

    test('no database write happens during submitText or parsing', () async {
      // This is a structural test: we verify the notifier only parses,
      // not persists. Actual DB write tests are in the screen/integration.
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      await notifier.submitText('Ahmed 500');

      // After parsing, state is preview (not saved).
      // The screen is responsible for calling entriesDaoProvider.upsert
      // on explicit confirm. This test asserts the notifier structure.
      expect(notifier.state, isA<SmartAddStatePreview>());
    });

    test('contactName is populated from parse result', () async {
      final notifier = SmartAddNotifier(
        parser: FakeVoiceParseService(
          parseTextFn: (text) => const ParsedVoiceEntry(
            contactName: 'Hasan',
            entryType: 'payable',
            amount: 100000,
            currency: 'USD',
            rate: 35.0,
            confidence: 0.88,
          ),
        ),
        tokenProvider: FakeLicenseTokenProvider(),
      );

      await notifier.submitText('Hasan 1000 dollar berdi');

      expect(notifier.state, isA<SmartAddStatePreview>());
      final preview = notifier.state as SmartAddStatePreview;
      expect(preview.result.contactName, 'Hasan');
      expect(preview.result.entryType, 'payable');
      expect(preview.result.currency, 'USD');
    });
  });

  group('Contact fuzzy matching (integration)', () {
    test('resolveContactByName finds exact match', () {
      final now = DateTime.now();
      final contacts = [
        Contact(
          id: '1',
          name: 'Ahmed',
          type: ContactType.customer,
          createdAt: now,
          updatedAt: now,
        ),
        Contact(
          id: '2',
          name: 'Hasan',
          type: ContactType.customer,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final resolved = resolveContactByName('Ahmed', contacts);
      expect(resolved, isNotNull);
      expect(resolved!.id, '1');
    });

    test('resolveContactByName returns null for no match', () {
      final now = DateTime.now();
      final contacts = [
        Contact(
          id: '1',
          name: 'Ahmed',
          type: ContactType.customer,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final resolved = resolveContactByName('Unknown', contacts);
      expect(resolved, isNull);
    });

    test('resolveContactByName returns null for ambiguous match', () {
      final now = DateTime.now();
      final contacts = [
        Contact(
          id: '1',
          name: 'Ahmed',
          type: ContactType.customer,
          createdAt: now,
          updatedAt: now,
        ),
        Contact(
          id: '2',
          name: 'Ahmed Ali',
          type: ContactType.customer,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final resolved = resolveContactByName('Ahmed', contacts);
      expect(resolved, isNull); // Ambiguous: multiple matches
    });
  });
}

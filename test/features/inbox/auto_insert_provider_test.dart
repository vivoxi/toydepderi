import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/features/inbox/presentation/auto_insert_provider.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';

class _TokenProvider implements LicenseTokenProvider {
  @override
  Future<String> deviceId() async => 'device';

  @override
  Future<String> token() async => 'token';
}

class _Parser implements VoiceParseService {
  _Parser({this.failPaths = const {}, this.offlinePaths = const {}});

  final Set<String> failPaths;
  final Set<String> offlinePaths;
  final List<String> calls = [];

  @override
  Future<ParsedVoiceEntry> parse(
    String audioFilePath,
    String licenseToken,
    String deviceId,
  ) async {
    calls.add(audioFilePath);
    if (offlinePaths.contains(audioFilePath)) {
      throw const NoInternetException();
    }
    if (failPaths.contains(audioFilePath)) {
      throw const VoiceParseException('bad audio');
    }
    return const ParsedVoiceEntry(
      contactName: 'Aman',
      amount: 10000,
      currency: 'TMT',
      rate: 20,
    );
  }

  @override
  Future<ParsedVoiceEntry> parseText(
    String text,
    String licenseToken,
    String deviceId,
  ) {
    throw UnimplementedError();
  }
}

QuickCaptureRow _capture(String id) {
  final now = DateTime(2026, 6, 10);
  return QuickCaptureRow(
    id: id,
    kind: 'voice',
    filePath: '/$id.m4a',
    durationMs: 1000,
    status: 'pending',
    isDeleted: false,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('parseCapture exposes parsed values as ready state', () async {
    final notifier = AutoInsertNotifier(
      parser: _Parser(),
      tokenProvider: _TokenProvider(),
    );
    addTearDown(notifier.dispose);

    await notifier.parseCapture(_capture('one'));

    final state = notifier.state.item('one');
    expect(state, isA<AutoInsertReady>());
    expect((state as AutoInsertReady).result.contactName, 'Aman');
    expect(state.result.amount, 10000);
  });

  test('parseAll continues after one capture fails', () async {
    final parser = _Parser(failPaths: {'/bad.m4a'});
    final notifier = AutoInsertNotifier(
      parser: parser,
      tokenProvider: _TokenProvider(),
    );
    addTearDown(notifier.dispose);

    await notifier.parseAll([
      _capture('first'),
      _capture('bad'),
      _capture('last'),
    ]);

    expect(parser.calls, ['/first.m4a', '/bad.m4a', '/last.m4a']);
    expect(notifier.state.item('first'), isA<AutoInsertReady>());
    expect(notifier.state.item('bad'), isA<AutoInsertError>());
    expect(notifier.state.item('last'), isA<AutoInsertReady>());
    expect(notifier.state.parsingAll, isFalse);
  });

  test('offline parse is distinguishable for localized fallback', () async {
    final notifier = AutoInsertNotifier(
      parser: _Parser(offlinePaths: {'/one.m4a'}),
      tokenProvider: _TokenProvider(),
    );
    addTearDown(notifier.dispose);

    await notifier.parseCapture(_capture('one'));

    final state = notifier.state.item('one') as AutoInsertError;
    expect(state.isOffline, isTrue);
  });
}

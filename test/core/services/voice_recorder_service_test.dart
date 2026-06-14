import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:toy_depderi/core/services/voice_recorder_service.dart';
import 'package:record/record.dart';

// ── Test doubles ──────────────────────────────────────────────────────────────

class _DeniedPermission implements PermissionChecker {
  @override
  Future<bool> requestMicrophonePermission() async => false;
}

class _GrantedPermission implements PermissionChecker {
  @override
  Future<bool> requestMicrophonePermission() async => true;
}

class _FakeRecorder implements AbstractAudioRecorder {
  bool started = false;
  bool stopped = false;
  String? startedPath;
  final String returnPath;

  _FakeRecorder({this.returnPath = '/tmp/fake_voice.m4a'});

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    started = true;
    startedPath = path;
  }

  @override
  Future<String?> stop() async {
    stopped = true;
    return returnPath;
  }

  @override
  Future<void> dispose() async {}

  @override
  Stream<Amplitude> onAmplitudeChanged({required Duration interval}) =>
      const Stream.empty();
}

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  group('VoiceRecorderService', () {
    test(
        'startRecording throws MicrophonePermissionDeniedException when mic permission denied',
        () async {
      final svc = VoiceRecorderService(
        recorder: _FakeRecorder(),
        permission: _DeniedPermission(),
      );

      expect(
        () => svc.startRecording(),
        throwsA(isA<MicrophonePermissionDeniedException>()),
      );
    });

    test(
        'startRecording calls recorder.start() with an .m4a temp path when permission granted',
        () async {
      final fakeRecorder = _FakeRecorder();
      final svc = VoiceRecorderService(
        recorder: fakeRecorder,
        permission: _GrantedPermission(),
      );

      await svc.startRecording();

      expect(fakeRecorder.started, isTrue);
      expect(fakeRecorder.startedPath, endsWith('.m4a'));
    });

    test('startRecording writes to the caller-provided documents path',
        () async {
      final fakeRecorder = _FakeRecorder();
      final svc = VoiceRecorderService(
        recorder: fakeRecorder,
        permission: _GrantedPermission(),
      );
      final dir = Directory.systemTemp.createTempSync('voice_destination_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}/captures/voice/capture.m4a';

      await svc.startRecording(path: path);

      expect(fakeRecorder.startedPath, path);
      expect(Directory('${dir.path}/captures/voice').existsSync(), isTrue);
    });

    test('stopRecording returns the path from recorder.stop()', () async {
      final fakeRecorder = _FakeRecorder(returnPath: '/tmp/voice_123.m4a');
      final svc = VoiceRecorderService(
        recorder: fakeRecorder,
        permission: _GrantedPermission(),
      );

      await svc.startRecording();
      final path = await svc.stopRecording();

      expect(path, '/tmp/voice_123.m4a');
    });
  });
}

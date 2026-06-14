import 'dart:io';

import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

// ── Abstractions for testability ──────────────────────────────────────────────

/// Thin interface over the platform-level audio recorder so that production
/// code and tests can inject different implementations.
abstract class AbstractAudioRecorder {
  Future<void> start(RecordConfig config, {required String path});
  Future<String?> stop();
  Future<void> dispose();

  /// Emits [Amplitude] events at the given [interval].
  /// Implementations backed by platform channels delegate to
  /// [AudioRecorder.onAmplitudeChanged]; test stubs return [Stream.empty()].
  Stream<Amplitude> onAmplitudeChanged({required Duration interval});
}

/// Wraps `record`'s concrete [AudioRecorder] to implement [AbstractAudioRecorder].
class AudioRecorderAdapter implements AbstractAudioRecorder {
  final AudioRecorder _recorder;

  AudioRecorderAdapter() : _recorder = AudioRecorder();

  @override
  Future<void> start(RecordConfig config, {required String path}) =>
      _recorder.start(config, path: path);

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  Future<void> dispose() => _recorder.dispose();

  @override
  Stream<Amplitude> onAmplitudeChanged({required Duration interval}) =>
      _recorder.onAmplitudeChanged(interval);
}

/// Abstraction over microphone permission requests.
abstract class PermissionChecker {
  Future<bool> requestMicrophonePermission();
}

/// Production [PermissionChecker] backed by `permission_handler`.
class PermissionHandlerChecker implements PermissionChecker {
  @override
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }
}

// ── Service ───────────────────────────────────────────────────────────────────

/// Records audio from the device microphone and returns the file path.
///
/// Usage:
/// ```dart
/// await service.startRecording();
/// // ... user speaks ...
/// final path = await service.stopRecording();
/// ```
///
/// Throws [MicrophonePermissionDeniedException] if the user denies mic access.
class VoiceRecorderService {
  final AbstractAudioRecorder _recorder;
  final PermissionChecker _permission;

  VoiceRecorderService({
    AbstractAudioRecorder? recorder,
    PermissionChecker? permission,
  })  : _recorder = recorder ?? AudioRecorderAdapter(),
        _permission = permission ?? PermissionHandlerChecker();

  String? _currentPath;

  /// Requests microphone permission and starts recording to [path], or to a
  /// temporary `.m4a` file when no destination is supplied.
  Future<void> startRecording({String? path}) async {
    final granted = await _permission.requestMicrophonePermission();
    if (!granted) throw const MicrophonePermissionDeniedException();

    _currentPath = path ??
        '${Directory.systemTemp.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await File(_currentPath!).parent.create(recursive: true);

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: _currentPath!,
    );
  }

  /// Stops the current recording and returns the audio file path.
  Future<String> stopRecording() async {
    final path = await _recorder.stop();
    return path ??
        _currentPath ??
        (throw StateError('No recording in progress'));
  }

  /// Emits normalised amplitude values for the waveform UI.
  /// Delegates to [AbstractAudioRecorder.onAmplitudeChanged].
  Stream<Amplitude> amplitudeStream({
    Duration interval = const Duration(milliseconds: 80),
  }) =>
      _recorder.onAmplitudeChanged(interval: interval);

  /// Releases recorder resources. Call on widget dispose.
  Future<void> dispose() => _recorder.dispose();
}

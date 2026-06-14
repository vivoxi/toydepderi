import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/services/license_service.dart';
import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/core/services/voice_recorder_service.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_matcher.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:record/record.dart';

// ── State ──────────────────────────────────────────────────────────────────────

sealed class VoiceState {
  const VoiceState();
}

class VoiceStateIdle extends VoiceState {
  const VoiceStateIdle();
}

class VoiceStateRecording extends VoiceState {
  /// 7 normalised amplitude values (0..1), FIFO ring buffer.
  final List<double> amplitudes;
  const VoiceStateRecording({
    this.amplitudes = const [0, 0, 0, 0, 0, 0, 0],
  });
}

class VoiceStateParsing extends VoiceState {
  const VoiceStateParsing();
}

class VoiceStatePreview extends VoiceState {
  final ParsedVoiceEntry result;
  const VoiceStatePreview(this.result);
}

class VoiceStateError extends VoiceState {
  final String message;
  const VoiceStateError(this.message);
}

// ── License token abstraction ──────────────────────────────────────────────────

/// Provides the raw signed license token and device ID needed by the parse call.
abstract class LicenseTokenProvider {
  Future<String> token();
  Future<String> deviceId();
}

/// Production implementation — reads from [FlutterSecureStorage] using the
/// same keys written by [LicenseServiceSupabase].
class SecureStorageLicenseTokenProvider implements LicenseTokenProvider {
  final FlutterSecureStorage _storage;
  const SecureStorageLicenseTokenProvider(this._storage);

  @override
  Future<String> token() async {
    final device = await deviceId();
    final licenseToken = await _activeStoredToken(
      key: 'license_token',
      deviceId: device,
      requireTrial: false,
    );
    if (licenseToken != null) return licenseToken;

    final trialToken = await _activeStoredToken(
      key: 'trial_token',
      deviceId: device,
      requireTrial: true,
    );
    if (trialToken != null) return trialToken;

    // In debug builds the mock parser may be used without a public key. Keep a
    // simple fallback so local smoke paths don't fail before reaching the mock.
    return await _storage.read(key: 'license_token') ??
        await _storage.read(key: 'trial_token') ??
        '';
  }

  @override
  Future<String> deviceId() async =>
      await _storage.read(key: 'device_id') ?? 'unknown';

  Future<String?> _activeStoredToken({
    required String key,
    required String deviceId,
    required bool requireTrial,
  }) async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;

    final publicKeyPem = licensePublicKeyPemFromEnvironment();
    if (publicKeyPem == null) return null;

    try {
      final token = verifySignedLicenseToken(raw, publicKeyPem: publicKeyPem);
      if (token.deviceId != deviceId) return null;
      if (token.expiresAt.isBefore(DateTime.now())) return null;
      if (requireTrial && (token.plan != 'pro_trial' || !token.trial)) {
        return null;
      }
      if (!requireTrial && token.trial) return null;
      return raw;
    } catch (_) {
      return null;
    }
  }
}

// ── Notifier ───────────────────────────────────────────────────────────────────

class VoiceNotifier extends StateNotifier<VoiceState> {
  final VoiceRecorderService _recorder;
  final VoiceParseService _parser;
  final LicenseTokenProvider _tokenProvider;

  String? _tempFilePath;
  StreamSubscription<Amplitude>? _amplitudeSub;

  // Mutable amplitude ring buffer (7 slots).
  List<double> _amplitudes = List.filled(7, 0.0);

  VoiceNotifier({
    required VoiceRecorderService recorder,
    required VoiceParseService parser,
    required LicenseTokenProvider tokenProvider,
  })  : _recorder = recorder,
        _parser = parser,
        _tokenProvider = tokenProvider,
        super(const VoiceStateIdle());

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Starts recording. Transitions: idle → recording | error(MicDenied).
  Future<void> startRecording() async {
    try {
      await _recorder.startRecording();
      _amplitudes = List.filled(7, 0.0);
      _amplitudeSub =
          _recorder.amplitudeStream().listen(_onAmplitude, onError: (_) {});
      state = VoiceStateRecording(amplitudes: List.unmodifiable(_amplitudes));
    } on MicrophonePermissionDeniedException {
      state = const VoiceStateError('Mikrofon rugsat berilmedi');
    }
  }

  /// Stops recording and calls the AI parse service.
  /// Transitions: recording → parsing → preview | error.
  Future<void> stopAndParse() async {
    _amplitudeSub?.cancel();
    _amplitudeSub = null;
    state = const VoiceStateParsing();
    try {
      final filePath = await _recorder.stopRecording();
      _tempFilePath = filePath;
      final token = await _tokenProvider.token();
      final device = await _tokenProvider.deviceId();
      final result = await _parser.parse(filePath, token, device);
      state = VoiceStatePreview(result);
    } on NoInternetException {
      state = const VoiceStateError('Internet ýok. Ses giriziş elýeterli däl.');
    } on VoiceParseException catch (e) {
      state = VoiceStateError(e.message);
    } catch (e) {
      state = VoiceStateError(e.toString());
    }
  }

  /// Returns to idle after an error, discarding temp file.
  void retry() {
    _deleteTemp();
    state = const VoiceStateIdle();
  }

  /// Loads a result parsed elsewhere (for example, an Inbox capture) into the
  /// existing editable confirmation flow.
  void loadPreview(ParsedVoiceEntry result) {
    state = VoiceStatePreview(result);
  }

  /// Resets to idle from any state, cleaning up recorder and temp file.
  void reset() {
    _amplitudeSub?.cancel();
    _amplitudeSub = null;
    _deleteTemp();
    state = const VoiceStateIdle();
  }

  /// Pure in-memory fuzzy contact resolver — delegates to the shared
  /// [resolveContactByName] (also used by Smart Add).
  Contact? resolveContact(String? parsedName, List<Contact> allContacts) =>
      resolveContactByName(parsedName, allContacts);

  // ── Private ────────────────────────────────────────────────────────────────

  void _onAmplitude(Amplitude amp) {
    // Normalise dBFS (clamped −50..0) to 0..1
    const min = -50.0;
    const max = 0.0;
    final norm = ((amp.current - min) / (max - min)).clamp(0.0, 1.0);
    // FIFO ring buffer: drop oldest, append newest
    _amplitudes = [..._amplitudes.sublist(1), norm];
    if (state is VoiceStateRecording) {
      state = VoiceStateRecording(amplitudes: List.unmodifiable(_amplitudes));
    }
  }

  void _deleteTemp() {
    final path = _tempFilePath;
    if (path == null) return;
    _tempFilePath = null;
    try {
      File(path).deleteSync();
    } on PathNotFoundException {
      // File already gone — ignore
    }
  }

  @override
  void dispose() {
    _amplitudeSub?.cancel();
    _deleteTemp();
    super.dispose();
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final voiceNotifierProvider =
    StateNotifierProvider.autoDispose<VoiceNotifier, VoiceState>((ref) {
  return VoiceNotifier(
    recorder: ref.watch(voiceRecorderServiceProvider),
    parser: ref.watch(voiceParseServiceProvider),
    tokenProvider:
        const SecureStorageLicenseTokenProvider(FlutterSecureStorage()),
  );
});

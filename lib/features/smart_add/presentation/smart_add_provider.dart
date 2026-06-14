import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';

// ── State ──────────────────────────────────────────────────────────────────────

sealed class SmartAddState {
  const SmartAddState();
}

class SmartAddStateIdle extends SmartAddState {
  const SmartAddStateIdle();
}

class SmartAddStateParsing extends SmartAddState {
  const SmartAddStateParsing();
}

class SmartAddStatePreview extends SmartAddState {
  final ParsedVoiceEntry result;
  const SmartAddStatePreview(this.result);
}

class SmartAddStateError extends SmartAddState {
  final String message;
  const SmartAddStateError(this.message);
}

// ── Notifier ───────────────────────────────────────────────────────────────────

class SmartAddNotifier extends StateNotifier<SmartAddState> {
  final VoiceParseService _parser;
  final LicenseTokenProvider _tokenProvider;

  SmartAddNotifier({
    required VoiceParseService parser,
    required LicenseTokenProvider tokenProvider,
  })  : _parser = parser,
        _tokenProvider = tokenProvider,
        super(const SmartAddStateIdle());

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Parses typed text via the VoiceParseService.
  /// Transitions: idle → parsing → preview | error.
  /// NO database write occurs during parsing.
  Future<void> submitText(String text) async {
    if (text.trim().isEmpty) {
      state = const SmartAddStateError('Teksti ýok');
      return;
    }

    state = const SmartAddStateParsing();
    try {
      final token = await _tokenProvider.token();
      final device = await _tokenProvider.deviceId();
      // parseText is the text path; reuses the same LLM parse logic as voice.
      final result = await _parser.parseText(text, token, device);
      state = SmartAddStatePreview(result);
    } on NoInternetException {
      state = const SmartAddStateError('Internet ýok. Tekst giriziş elýeterli däl.');
    } on VoiceParseException catch (e) {
      state = SmartAddStateError(e.message);
    } catch (e) {
      state = SmartAddStateError(e.toString());
    }
  }

  /// Resets to idle from any state.
  void reset() {
    state = const SmartAddStateIdle();
  }

  /// Retries: transitions error back to idle.
  void retry() {
    state = const SmartAddStateIdle();
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final smartAddNotifierProvider =
    StateNotifierProvider.autoDispose<SmartAddNotifier, SmartAddState>((ref) {
  return SmartAddNotifier(
    parser: ref.watch(voiceParseServiceProvider),
    tokenProvider:
        const SecureStorageLicenseTokenProvider(FlutterSecureStorage()),
  );
});

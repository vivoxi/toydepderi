import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';

/// Parses an audio recording or text into a structured [ParsedVoiceEntry].
///
/// The caller is responsible for checking license state and connectivity
/// before invoking [parse] or [parseText].  The returned entry is NEVER persisted
/// automatically — the user must confirm before any DB write occurs.
abstract class VoiceParseService {
  /// Parses audio from disk.
  ///
  /// [audioFilePath] — path to the recorded audio file on disk.
  /// [licenseToken]  — full JSON string of the current license token,
  ///                   forwarded to the Edge Function for validation.
  /// [deviceId]      — stable device identifier bound to the license.
  Future<ParsedVoiceEntry> parse(
    String audioFilePath,
    String licenseToken,
    String deviceId,
  );

  /// Parses natural language text.
  ///
  /// [text]          — a natural language sentence describing a transaction.
  /// [licenseToken]  — full JSON string of the current license token,
  ///                   forwarded to the Edge Function for validation.
  /// [deviceId]      — stable device identifier bound to the license.
  Future<ParsedVoiceEntry> parseText(
    String text,
    String licenseToken,
    String deviceId,
  );
}

// ── Abstractions for dependency injection / testability ───────────────────────

/// Returns `true` when the device has any active network connection.
abstract class ConnectivityChecker {
  Future<bool> isOnline();
}

/// Connectivity check backed by the `connectivity_plus` package.
class ConnectivityCheckerImpl implements ConnectivityChecker {
  @override
  Future<bool> isOnline() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }
}

/// HTTP gateway that calls the `voice-parse` Edge Function.
/// Abstracted so tests can use a stub instead of real network calls.
abstract class VoiceParseGateway {
  /// Sends [audioBase64], [deviceId], and [licenseToken] to the Edge Function
  /// and returns the raw JSON response map.
  ///
  /// Throws on non-200 responses or network errors.
  Future<Map<String, dynamic>> parse({
    required String audioBase64,
    required String deviceId,
    required String licenseToken,
  });

  /// Sends [text], [deviceId], and [licenseToken] to the Edge Function
  /// and returns the raw JSON response map.
  ///
  /// Throws on non-200 responses or network errors.
  Future<Map<String, dynamic>> parseText({
    required String text,
    required String deviceId,
    required String licenseToken,
  });
}

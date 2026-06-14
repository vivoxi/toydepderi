/// Thrown when [VoiceParseServiceSupabase] detects no internet connectivity
/// before attempting to call the Edge Function.
class NoInternetException implements Exception {
  const NoInternetException();
  @override
  String toString() => 'NoInternetException';
}

/// Thrown when the voice-parse Edge Function returns an error or the
/// response cannot be parsed into a [ParsedVoiceEntry].
class VoiceParseException implements Exception {
  final String message;
  const VoiceParseException(this.message);
  @override
  String toString() => 'VoiceParseException: $message';
}

/// Thrown when the user denies microphone permission.
class MicrophonePermissionDeniedException implements Exception {
  const MicrophonePermissionDeniedException();
  @override
  String toString() => 'MicrophonePermissionDeniedException';
}

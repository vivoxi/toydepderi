import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/voice_parse_exceptions.dart';
import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';

sealed class AutoInsertItemState {
  const AutoInsertItemState();
}

class AutoInsertIdle extends AutoInsertItemState {
  const AutoInsertIdle();
}

class AutoInsertParsing extends AutoInsertItemState {
  const AutoInsertParsing();
}

class AutoInsertReady extends AutoInsertItemState {
  const AutoInsertReady(this.result);

  final ParsedVoiceEntry result;
}

class AutoInsertError extends AutoInsertItemState {
  const AutoInsertError({
    required this.message,
    this.isOffline = false,
  });

  final String message;
  final bool isOffline;
}

class AutoInsertState {
  const AutoInsertState({
    this.items = const {},
    this.parsingAll = false,
  });

  final Map<String, AutoInsertItemState> items;
  final bool parsingAll;

  AutoInsertItemState item(String captureId) =>
      items[captureId] ?? const AutoInsertIdle();

  AutoInsertState copyWith({
    Map<String, AutoInsertItemState>? items,
    bool? parsingAll,
  }) {
    return AutoInsertState(
      items: items ?? this.items,
      parsingAll: parsingAll ?? this.parsingAll,
    );
  }
}

class AutoInsertNotifier extends StateNotifier<AutoInsertState> {
  AutoInsertNotifier({
    required VoiceParseService parser,
    required LicenseTokenProvider tokenProvider,
  })  : _parser = parser,
        _tokenProvider = tokenProvider,
        super(const AutoInsertState());

  final VoiceParseService _parser;
  final LicenseTokenProvider _tokenProvider;

  Future<void> parseCapture(QuickCaptureRow capture) async {
    if (capture.kind != 'voice' || capture.status != 'pending') return;
    _setItem(capture.id, const AutoInsertParsing());
    try {
      final token = await _tokenProvider.token();
      final deviceId = await _tokenProvider.deviceId();
      final result = await _parser.parse(capture.filePath, token, deviceId);
      _setItem(capture.id, AutoInsertReady(result));
    } on NoInternetException catch (error) {
      _setItem(
        capture.id,
        AutoInsertError(message: error.toString(), isOffline: true),
      );
    } catch (error) {
      _setItem(capture.id, AutoInsertError(message: error.toString()));
    }
  }

  Future<void> parseAll(List<QuickCaptureRow> captures) async {
    if (state.parsingAll) return;
    state = state.copyWith(parsingAll: true);
    try {
      for (final capture in captures) {
        if (capture.kind == 'voice' && capture.status == 'pending') {
          await parseCapture(capture);
        }
      }
    } finally {
      state = state.copyWith(parsingAll: false);
    }
  }

  void clear(String captureId) {
    final next = Map<String, AutoInsertItemState>.from(state.items)
      ..remove(captureId);
    state = state.copyWith(items: next);
  }

  void _setItem(String captureId, AutoInsertItemState item) {
    state = state.copyWith(
      items: {
        ...state.items,
        captureId: item,
      },
    );
  }
}

final autoInsertTokenProvider = Provider<LicenseTokenProvider>((ref) {
  return const SecureStorageLicenseTokenProvider(FlutterSecureStorage());
});

final autoInsertProvider =
    StateNotifierProvider<AutoInsertNotifier, AutoInsertState>((ref) {
  return AutoInsertNotifier(
    parser: ref.watch(voiceParseServiceProvider),
    tokenProvider: ref.watch(autoInsertTokenProvider),
  );
});

// Voice auto-insert depended on the cloud parse backend, which Toý does not
// ship. Always disabled.
final autoInsertConfiguredProvider = Provider<bool>((ref) {
  return false;
});

final autoInsertOnlineProvider = FutureProvider.autoDispose<bool>((ref) {
  return ref.watch(connectivityCheckerProvider).isOnline();
});

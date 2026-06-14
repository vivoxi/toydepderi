import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/photo_capture_service.dart';
import 'package:toy_depderi/core/services/voice_recorder_service.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

// ── Pending count provider (for dashboard nudge) ──────────────────────────────

final pendingCaptureCountProvider = StreamProvider<int>((ref) {
  return ref.watch(quickCaptureDaoProvider).pendingCountStream();
});

// ── Capture list providers ─────────────────────────────────────────────────────

final pendingCapturesProvider = StreamProvider<List<QuickCaptureRow>>((ref) {
  return ref.watch(quickCaptureDaoProvider).watchPending();
});

/// When true, completed captures are shown in the inbox.
final showDoneCapturesProvider = StateProvider<bool>((ref) => false);

final allCapturesProvider = StreamProvider<List<QuickCaptureRow>>((ref) {
  return ref.watch(quickCaptureDaoProvider).watchAll();
});

final captureByIdProvider =
    FutureProvider.autoDispose.family<QuickCaptureRow?, String>((ref, id) {
  return ref.watch(quickCaptureDaoProvider).getById(id);
});

// ── Voice recording state ─────────────────────────────────────────────────────

enum CaptureRecordState { idle, recording, stopped }

class CaptureRecordNotifier extends StateNotifier<CaptureRecordState> {
  final VoiceRecorderService _recorder;
  static const int kMaxDurationMs = 90000;

  String? _filePath;
  int _startMs = 0;
  StreamSubscription<Amplitude>? _ampSub;
  Timer? _capTimer;

  final List<double> _amplitudes = List.filled(7, 0.0);
  List<double> get amplitudes => List.unmodifiable(_amplitudes);
  int elapsedMs = 0;

  CaptureRecordNotifier(this._recorder) : super(CaptureRecordState.idle);

  Future<void> startRecording() async {
    if (state != CaptureRecordState.idle) return;
    final dir = await PhotoCaptureService.capturesVoiceDir();
    _filePath = '${dir.path}/${const Uuid().v4()}.m4a';
    await _recorder.startRecording(path: _filePath);
    _startMs = DateTime.now().millisecondsSinceEpoch;
    elapsedMs = 0;
    _ampSub = _recorder.amplitudeStream().listen(_onAmp);
    _capTimer = Timer(
      const Duration(milliseconds: kMaxDurationMs),
      () async => await stopRecording(),
    );
    state = CaptureRecordState.recording;
  }

  Future<String?> stopRecording() async {
    if (state != CaptureRecordState.recording) return null;
    _capTimer?.cancel();
    _ampSub?.cancel();
    elapsedMs = DateTime.now().millisecondsSinceEpoch - _startMs;
    final path = await _recorder.stopRecording();
    _filePath = path;
    state = CaptureRecordState.stopped;
    return path;
  }

  Future<void> saveCapture(
    quickCaptureDao, {
    String? note,
  }) async {
    final path = _filePath;
    if (path == null) return;
    final now = DateTime.now();
    await quickCaptureDao.upsert(QuickCapturesCompanion.insert(
      id: const Uuid().v4(),
      kind: 'voice',
      filePath: path,
      durationMs: Value(elapsedMs > 0 ? elapsedMs : null),
      note: Value(note),
      createdAt: now,
      updatedAt: now,
    ));
    _filePath = null;
    state = CaptureRecordState.idle;
  }

  void discard() {
    _capTimer?.cancel();
    _ampSub?.cancel();
    final path = _filePath;
    if (path != null) {
      try {
        File(path).deleteSync();
      } catch (_) {}
    }
    _filePath = null;
    elapsedMs = 0;
    state = CaptureRecordState.idle;
  }

  void _onAmp(Amplitude amp) {
    const min = -50.0;
    const max = 0.0;
    final norm = ((amp.current - min) / (max - min)).clamp(0.0, 1.0);
    _amplitudes
      ..removeAt(0)
      ..add(norm);
    state = CaptureRecordState.recording;
  }

  @override
  void dispose() {
    _capTimer?.cancel();
    _ampSub?.cancel();
    super.dispose();
  }
}

final captureRecordNotifierProvider = StateNotifierProvider.autoDispose<
    CaptureRecordNotifier, CaptureRecordState>((ref) {
  return CaptureRecordNotifier(ref.watch(voiceRecorderServiceProvider));
});

// ── Photo capture provider ────────────────────────────────────────────────────

final photoCaptureServiceProvider = Provider<PhotoCaptureService>(
  (ref) => PhotoCaptureService(),
);

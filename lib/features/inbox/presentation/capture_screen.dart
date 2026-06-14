import 'dart:io';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  final _noteController = TextEditingController();
  String? _pendingPhotoPath;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final recordState = ref.watch(captureRecordNotifierProvider);
    final recordNotifier = ref.read(captureRecordNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.captureVoice),
        leading:
            BackButton(onPressed: () => _handleBack(context, recordNotifier)),
      ),
      body: _pendingPhotoPath != null
          ? _buildPhotoPreview(context, l)
          : _buildVoiceCapture(context, l, recordState, recordNotifier),
    );
  }

  Widget _buildVoiceCapture(
    BuildContext context,
    AppLocalizations l,
    CaptureRecordState recordState,
    CaptureRecordNotifier notifier,
  ) {
    final isRecording = recordState == CaptureRecordState.recording;
    final isStopped = recordState == CaptureRecordState.stopped;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          if (isRecording) ...[
            Text(l.captureRecording,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(
              _formatDuration(notifier.elapsedMs),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(l.captureTimeCap,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.text2)),
            const SizedBox(height: 24),
            _WaveformWidget(amplitudes: notifier.amplitudes),
          ],
          if (isStopped) ...[
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            Text(_formatDuration(notifier.elapsedMs),
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: l.captureOptionalNote,
                border: const OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => notifier.discard(),
                    child: Text(l.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      final note = _noteController.text.trim();
                      await notifier.saveCapture(
                        ref.read(quickCaptureDaoProvider),
                        note: note.isEmpty ? null : note,
                      );
                      if (context.mounted) context.pop();
                    },
                    child: Text(l.captureSaveNote),
                  ),
                ),
              ],
            ),
          ],
          const Spacer(),
          if (!isStopped)
            GestureDetector(
              onTap: isRecording
                  ? () => notifier.stopRecording()
                  : () => notifier.startRecording(),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isRecording ? Colors.red : AppColors.primary,
                ),
                child: Icon(
                  isRecording ? Icons.stop : Icons.mic,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          if (!isRecording && !isStopped) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SpeedDialButton(
                  icon: Icons.camera_alt,
                  label: l.capturePhoto,
                  onTap: () => _capturePhoto(context, ImageSource.camera),
                ),
                const SizedBox(width: 16),
                _SpeedDialButton(
                  icon: Icons.photo_library,
                  label: l.captureGallery,
                  onTap: () => _capturePhoto(context, ImageSource.gallery),
                ),
              ],
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPhotoPreview(BuildContext context, AppLocalizations l) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_pendingPhotoPath!),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              hintText: l.captureOptionalNote,
              border: const OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    try {
                      File(_pendingPhotoPath!).deleteSync();
                    } catch (_) {}
                    _pendingPhotoPath = null;
                  }),
                  child: Text(l.capturePhotoRetake),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _savePhoto(context),
                  child: Text(l.captureSaveNote),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _capturePhoto(BuildContext context, ImageSource source) async {
    final svc = ref.read(photoCaptureServiceProvider);
    final path = source == ImageSource.camera
        ? await svc.captureFromCamera()
        : await svc.pickFromGallery();
    if (path == null) return;
    setState(() => _pendingPhotoPath = path);
  }

  Future<void> _savePhoto(BuildContext context) async {
    final path = _pendingPhotoPath;
    if (path == null) return;
    final now = DateTime.now();
    final note = _noteController.text.trim();
    await ref.read(quickCaptureDaoProvider).upsert(
          QuickCapturesCompanion.insert(
            id: const Uuid().v4(),
            kind: 'photo',
            filePath: path,
            note: Value(note.isEmpty ? null : note),
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (context.mounted) context.pop();
  }

  void _handleBack(BuildContext context, CaptureRecordNotifier notifier) {
    notifier.discard();
    final photoPath = _pendingPhotoPath;
    if (photoPath != null) {
      try {
        File(photoPath).deleteSync();
      } on FileSystemException {
        // The file may already have been removed by the platform.
      }
    }
    context.pop();
  }

  String _formatDuration(int ms) {
    final secs = ms ~/ 1000;
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _WaveformWidget extends StatelessWidget {
  final List<double> amplitudes;
  const _WaveformWidget({required this.amplitudes});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: amplitudes.map((amp) {
          final h = (amp * 40 + 4).clamp(4.0, 44.0);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              width: 5,
              height: h,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SpeedDialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SpeedDialButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

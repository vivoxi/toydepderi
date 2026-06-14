import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_audio_player.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_providers.dart';

class CaptureSourcePanel extends ConsumerWidget {
  const CaptureSourcePanel({
    super.key,
    required this.captureId,
  });

  final String captureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capture = ref.watch(captureByIdProvider(captureId));
    return capture.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, __) => const SizedBox.shrink(),
      data: (row) {
        if (row == null) return const SizedBox.shrink();
        final l = AppLocalizations.of(context)!;
        final file = File(row.filePath);
        final exists = file.existsSync();
        final isPhoto = row.kind == 'photo';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isPhoto ? Icons.image_outlined : Icons.mic_none_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.inboxTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  if (!exists)
                    Tooltip(
                      message: l.captureNotOnDevice,
                      child: const Icon(
                        Icons.cloud_off_outlined,
                        size: 18,
                        color: AppColors.text3,
                      ),
                    ),
                ],
              ),
              if (row.note != null && row.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(row.note!),
              ],
              if (isPhoto && exists) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => _showPhoto(context, file),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      file,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
              if (!isPhoto && exists) ...[
                const SizedBox(height: 6),
                CaptureAudioPlayer(
                  filePath: row.filePath,
                  durationMs: row.durationMs,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showPhoto(BuildContext context, File file) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5,
              child: Image.file(file),
            ),
          ),
        ),
      ),
    );
  }
}

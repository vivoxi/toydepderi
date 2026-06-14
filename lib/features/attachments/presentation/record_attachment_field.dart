import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';

class RecordAttachmentField extends StatelessWidget {
  final RecordAttachmentController controller;
  final bool compact;

  const RecordAttachmentField({
    super.key,
    required this.controller,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!compact) ...[
              Text(
                l.attachments.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: AppColors.text3,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed:
                      controller.busy ? null : () => _showImageSource(context),
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: Text(l.attachPhoto),
                ),
                OutlinedButton.icon(
                  onPressed:
                      controller.busy ? null : () => _addDocument(context),
                  icon: const Icon(Icons.attach_file_rounded, size: 18),
                  label: Text(l.attachDocument),
                ),
              ],
            ),
            if (controller.busy) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            if (controller.items.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final item in controller.items) ...[
                _AttachmentTile(
                  item: item,
                  onRemove: () => controller.remove(item),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ],
        );
      },
    );
  }

  Future<void> _showImageSource(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l.camera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.gallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      await controller.addImage(source);
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  Future<void> _addDocument(BuildContext context) async {
    try {
      await controller.addDocument();
    } on AttachmentTooLargeException {
      if (context.mounted) {
        final l = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.attachmentTooLarge)),
        );
      }
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  void _showError(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l.attachmentFailed)),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  final RecordAttachmentItem item;
  final VoidCallback onRemove;

  const _AttachmentTile({
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(item.filePath);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: SizedBox(
              width: 42,
              height: 42,
              child:
                  item.kind == RecordAttachmentKind.image && file.existsSync()
                      ? Image.file(file, fit: BoxFit.cover)
                      : const ColoredBox(
                          color: AppColors.surface,
                          child: Icon(
                            Icons.description_outlined,
                            color: AppColors.text2,
                          ),
                        ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.fileName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            icon: const Icon(
              Icons.close_rounded,
              size: 19,
              color: AppColors.text2,
            ),
          ),
        ],
      ),
    );
  }
}

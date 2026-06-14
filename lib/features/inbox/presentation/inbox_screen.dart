import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/inbox/presentation/auto_insert_confirm_card.dart';
import 'package:toy_depderi/features/inbox/presentation/auto_insert_provider.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_audio_player.dart';
import 'package:toy_depderi/features/inbox/presentation/inbox_providers.dart';
import 'package:toy_depderi/features/inbox/presentation/text_note_sheet.dart';
import 'package:intl/intl.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final showDone = ref.watch(showDoneCapturesProvider);
    final capturesAsync = showDone
        ? ref.watch(allCapturesProvider)
        : ref.watch(pendingCapturesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.inboxTitle),
        actions: [
          IconButton(
            icon: Icon(showDone ? Icons.visibility_off : Icons.visibility),
            tooltip: showDone ? l.inboxHideDone : l.inboxShowDone,
            onPressed: () =>
                ref.read(showDoneCapturesProvider.notifier).state = !showDone,
          ),
        ],
      ),
      body: capturesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (captures) {
          if (captures.isEmpty) {
            return Center(
              child: Text(
                l.inboxEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.text2),
              ),
            );
          }
          return Column(
            children: [
              const AutoInsertConfirmCard(),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: captures.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) => _CaptureRow(capture: captures[i]),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddNoteMenu(context, ref, l),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddNoteMenu(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) async {
    final kind = await showModalBottomSheet<_NoteKind>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.mic_outlined),
                title: Text(l.voiceNoteTile),
                onTap: () => Navigator.pop(sheetContext, _NoteKind.voice),
              ),
              ListTile(
                leading: const Icon(Icons.edit_note_outlined),
                title: Text(l.textNoteTile),
                onTap: () => Navigator.pop(sheetContext, _NoteKind.text),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || kind == null) return;
    switch (kind) {
      case _NoteKind.voice:
        context.push('/app/capture');
      case _NoteKind.text:
        await showTextNoteSheet(context, ref);
    }
  }
}

enum _NoteKind { voice, text }

class _CaptureRow extends ConsumerWidget {
  final QuickCaptureRow capture;
  const _CaptureRow({required this.capture});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final isVoice = capture.kind == 'voice';
    final isText = capture.kind == 'text';
    final isDone = capture.status == 'done';
    final fileExists = isText || File(capture.filePath).existsSync();
    final autoInsertState =
        ref.watch(autoInsertProvider.select((state) => state.item(capture.id)));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isText
                      ? Icons.sticky_note_2_outlined
                      : (isVoice ? Icons.mic : Icons.image),
                  color: isDone ? AppColors.text2 : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('dd.MM.yyyy HH:mm')
                            .format(capture.createdAt.toLocal()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (isVoice && capture.durationMs != null)
                        Text(
                          _formatDuration(capture.durationMs!),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                if (isDone)
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                if (!fileExists)
                  Tooltip(
                    message: l.captureNotOnDevice,
                    child: const Icon(Icons.cloud_off,
                        size: 18, color: AppColors.text2),
                  ),
              ],
            ),
            if (capture.note != null && capture.note!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(capture.note!,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (isVoice && fileExists) ...[
              const SizedBox(height: 8),
              CaptureAudioPlayer(
                filePath: capture.filePath,
                durationMs: capture.durationMs,
              ),
            ],
            if (!isVoice && !isText && fileExists) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _showPhoto(context),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(capture.filePath),
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      height: 120,
                      child: Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
                ),
              ),
            ],
            if (isVoice && !isDone) ...[
              const SizedBox(height: 8),
              _AutoInsertRow(
                capture: capture,
                state: autoInsertState,
              ),
            ],
            if (!isDone) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _confirmDelete(context, ref, l),
                    child: Text(l.delete,
                        style: const TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed:
                        fileExists ? () => _showCreateMenu(context, l) : null,
                    child: Text(l.inboxCreateEntry),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateMenu(
    BuildContext context,
    AppLocalizations l,
  ) async {
    final route = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text(l.addEntry),
              onTap: () => Navigator.pop(sheetContext, '/app/entries/new'),
            ),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(l.addPayment),
              onTap: () => Navigator.pop(sheetContext, '/app/payments/new'),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: Text(l.addExpense),
              onTap: () => Navigator.pop(sheetContext, '/app/expenses/new'),
            ),
          ],
        ),
      ),
    );
    if (route != null && context.mounted) {
      context.push('$route?captureId=${capture.id}');
    }
  }

  void _showPhoto(BuildContext context) {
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
              child: Image.file(File(capture.filePath)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, AppLocalizations l) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.inboxDeleteCapture,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l.inboxDeleteCaptureBody),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(l.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    child: Text(l.delete),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await ref.read(quickCaptureDaoProvider).softDelete(capture.id);
    }
  }

  String _formatDuration(int ms) {
    final secs = ms ~/ 1000;
    final m = secs ~/ 60;
    final s = secs % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class _AutoInsertRow extends ConsumerWidget {
  const _AutoInsertRow({
    required this.capture,
    required this.state,
  });

  final QuickCaptureRow capture;
  final AutoInsertItemState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    if (state is AutoInsertParsing) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (state case AutoInsertReady(:final result)) {
      final amount =
          CurrencyService().formatAmount(result.amount, result.currency);
      final typeLabel = switch (result.kind) {
        'expense' => l.expense,
        'payment' => result.flow == 'out'
            ? l.directionSentLabel
            : l.directionReceivedLabel,
        _ => result.entryType == 'payable' ? l.payable : l.receivable,
      };
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.autoInsertConfirmTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              result.contactName ?? l.autoInsertContactUnresolved,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '$typeLabel · $amount ${result.currency} · '
              '${result.date ?? l.today}',
            ),
            if ((result.note ?? result.transcript)?.trim().isNotEmpty ?? false)
              Text(
                (result.note ?? result.transcript)!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push(
                      '/app/auto-insert/${capture.id}',
                      extra: result,
                    ),
                    child: Text(l.autoInsertConfirmCancel),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () => context.push(
                      '/app/auto-insert/${capture.id}?confirm=1',
                      extra: result,
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l.autoInsertConfirmSave),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final error = state is AutoInsertError ? state as AutoInsertError : null;
    final canUse = ref.watch(canUseAutoInsertProvider);
    final configured = ref.watch(autoInsertConfiguredProvider);
    final online = ref.watch(autoInsertOnlineProvider).valueOrNull ?? false;
    final available =
        configured && online && File(capture.filePath).existsSync();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          Text(
            error.isOffline
                ? l.autoInsertNoNetwork
                : l.autoInsertError(error.message),
            style: const TextStyle(color: AppColors.negativeOn, fontSize: 12),
          )
        else if (!configured)
          Text(
            l.autoInsertNotConfigured,
            style: const TextStyle(color: AppColors.text3, fontSize: 12),
          )
        else if (!online)
          Text(
            l.autoInsertNoNetwork,
            style: const TextStyle(color: AppColors.text3, fontSize: 12),
          ),
        OutlinedButton.icon(
          onPressed:
              canUse && !available ? null : () => _parse(context, ref, canUse),
          icon: const Icon(Icons.auto_awesome_rounded),
          label: Text(l.autoInsertButton),
        ),
      ],
    );
  }

  Future<void> _parse(
    BuildContext context,
    WidgetRef ref,
    bool canUse,
  ) async {
    final l = AppLocalizations.of(context)!;
    if (!canUse) {
      await showUpgradeSheet(context, ref, reason: l.proFeatureAutoInsert);
      return;
    }
    await ref.read(autoInsertProvider.notifier).parseCapture(capture);
  }
}

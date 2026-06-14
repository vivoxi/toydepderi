import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:uuid/uuid.dart';

/// Opens the quick text-note sheet. Saves a `kind: 'text'` quick capture and
/// confirms with a snackbar that links to the notes page, so first-time users
/// learn where their note went.
Future<void> showTextNoteSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _TextNoteSheetBody(
        onSave: (note) async {
          final now = DateTime.now();
          await ref.read(quickCaptureDaoProvider).upsert(
                QuickCapturesCompanion.insert(
                  id: const Uuid().v4(),
                  kind: 'text',
                  filePath: '',
                  status: const Value('pending'),
                  note: Value(note),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        },
      ),
    ),
  );
}

class _TextNoteSheetBody extends StatefulWidget {
  final Future<void> Function(String note) onSave;
  const _TextNoteSheetBody({required this.onSave});
  @override
  State<_TextNoteSheetBody> createState() => _TextNoteSheetBodyState();
}

class _TextNoteSheetBodyState extends State<_TextNoteSheetBody> {
  final _controller = TextEditingController();
  bool _saving = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    await widget.onSave(_controller.text.trim());
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(
      content: Text(l.noteSavedToast),
      action: SnackBarAction(
        label: l.noteSavedView,
        onPressed: () => router.push('/app/inbox'),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.textNoteTile,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l.textNoteHint),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _controller.text.trim().isEmpty || _saving ? null : _save,
            child: Text(l.captureSaveNote),
          ),
        ],
      ),
    );
  }
}

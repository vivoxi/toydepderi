import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/features/add/action_first_sheet.dart';
import 'package:toy_depderi/features/inbox/presentation/text_note_sheet.dart';

/// The universal "+" sheet. Delegates to the action-first flow: the user picks
/// an action first, then a person (or no person), then what it means. The
/// quick-note rows route voice/text capture to the notes page, not the ledger.
Future<void> showAddSheet(BuildContext context, WidgetRef ref) {
  return showActionFirstSheet(
    context,
    ref,
    onVoiceNote: () {
      Navigator.of(context).pop();
      context.push('/app/capture');
    },
    onTextNote: () {
      Navigator.of(context).pop();
      showTextNoteSheet(context, ref);
    },
  );
}

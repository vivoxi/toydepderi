import 'package:flutter/material.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

/// Shared visual chrome for every app dialog: a centered surface card with a
/// centered title, arbitrary [content], and an **equal-width** [actions] row.
/// Use this instead of a raw Material `AlertDialog` so all dialogs look
/// identical (no right-aligned, unequal-width Material actions).
class AppDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;

  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(child: content),
            const SizedBox(height: 22),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(height: 48, child: actions[i]),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined "cancel / dismiss" button styled for [AppDialog].
class DialogSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const DialogSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text2,
          side: const BorderSide(color: AppColors.divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
}

/// Filled primary / destructive button styled for [AppDialog].
class DialogPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool destructive;

  const DialogPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              destructive ? AppColors.negative : AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
}

/// App-styled confirmation dialog with two equal-width buttons. Labels default
/// to the localized "cancel"/"confirm" strings when not supplied, so callers
/// can never accidentally show untranslated text.
class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String body;
  final String? confirmLabel;
  final String? cancelLabel;
  final bool destructive;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.body,
    this.confirmLabel,
    this.cancelLabel,
    this.destructive = false,
  });

  /// Shows a confirmation dialog and returns true if confirmed, false otherwise.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String body,
    String? confirmLabel,
    String? cancelLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppDialog(
      title: title,
      content: Text(
        body,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: AppColors.text2,
        ),
      ),
      actions: [
        DialogSecondaryButton(
          label: cancelLabel ?? l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        DialogPrimaryButton(
          label: confirmLabel ?? l10n.confirm,
          destructive: destructive,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

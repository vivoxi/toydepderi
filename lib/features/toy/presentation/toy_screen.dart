import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/features/toy/data/toy_dao.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// The Toý tab — the event sequence (the spine) on live data.
class ToyScreen extends ConsumerWidget {
  const ToyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final toy = ref.watch(activeToyProvider).valueOrNull;
    final eventsAsync = ref.watch(toyEventsProvider);
    final totalGuests = ref.watch(toyTotalGuestsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Text(l10n.toyTitle, style: AppTextStyles.title),
            const SizedBox(height: 2),
            Text(
              toy?.title ?? '',
              style: const TextStyle(fontSize: 14, color: AppColors.text3),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: l10n.toyTotalGuests,
                    value: '$totalGuests',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: l10n.toyEvents,
                    value: '${eventsAsync.valueOrNull?.length ?? 0}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.toyEvents, style: AppTextStyles.bodyStrong),
                InkWell(
                  onTap: toy == null
                      ? null
                      : () => _openAddSheet(context, ref, toy.id),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.add_rounded,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(l10n.toyAddEvent,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            eventsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l10n.toyLoadError(e.toString()),
                    style: const TextStyle(color: AppColors.text3)),
              ),
              data: (events) {
                if (events.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(l10n.toyNoEvents,
                        style: const TextStyle(color: AppColors.text3)),
                  );
                }
                return ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: events.length,
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final ids = events.map((e) => e.event.id).toList();
                    final moved = ids.removeAt(oldIndex);
                    ids.insert(newIndex, moved);
                    ref.read(toyDaoProvider).reorderEvents(ids);
                  },
                  itemBuilder: (context, index) {
                    final e = events[index];
                    return _EventTile(
                      key: ValueKey(e.event.id),
                      item: e,
                      index: index,
                      onTap: () => _renameDialog(context, ref, e.event),
                      onDelete: () => _deleteEvent(context, ref, e),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.text3)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final EventWithHeadcount item;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _EventTile({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final EventRow e = item.event;
    final parts = <String>[
      if (e.scheduledDate != null) DateFormat('d MMM').format(e.scheduledDate!),
      if (e.venue != null && e.venue!.isNotEmpty) e.venue!,
    ];
    final subtitle = parts.join(' · ');

    return Dismissible(
      key: ValueKey('dismiss-${e.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        // Deletion (soft-archive) is handled by onDelete; the stream removes
        // the row, so we always return false to avoid Dismissible removing a
        // widget that is still in the tree.
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.negative,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          child: Row(
            children: [
              const Icon(Icons.circle_outlined,
                  size: 18, color: AppColors.text3),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text)),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.text3)),
                    ],
                  ],
                ),
              ),
              Text('${item.headcount}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2)),
              const SizedBox(width: 8),
              ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle_rounded,
                    size: 20, color: AppColors.text3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _openAddSheet(BuildContext context, WidgetRef ref, String toyId) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddEventSheet(toyId: toyId),
  );
}

class _AddEventSheet extends ConsumerStatefulWidget {
  final String toyId;
  const _AddEventSheet({required this.toyId});

  @override
  ConsumerState<_AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends ConsumerState<_AddEventSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    ref.read(toyDaoProvider).addEvent(toyId: widget.toyId, name: name);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.toyNewEvent, style: AppTextStyles.bodyStrong),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.toyEventNameHint),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: DialogPrimaryButton(label: l10n.toyAddButton, onPressed: _save),
          ),
        ],
      ),
    );
  }
}

Future<void> _renameDialog(
    BuildContext context, WidgetRef ref, EventRow e) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(text: e.name);
  await showDialog<void>(
    context: context,
    builder: (dctx) => AppDialog(
      title: l10n.toyRenameEvent,
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.toyEventNameHint),
      ),
      actions: [
        DialogSecondaryButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(dctx).pop(),
        ),
        DialogPrimaryButton(
          label: l10n.save,
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) ref.read(toyDaoProvider).renameEvent(e.id, name);
            Navigator.of(dctx).pop();
          },
        ),
      ],
    ),
  );
}

Future<void> _deleteEvent(
    BuildContext context, WidgetRef ref, EventWithHeadcount e) async {
  final l10n = AppLocalizations.of(context)!;
  if (e.headcount > 0) {
    final ok = await ConfirmationDialog.show(
      context,
      title: l10n.toyDeleteEventTitle,
      body: l10n.toyDeleteEventBody(e.event.name, e.headcount),
      confirmLabel: l10n.toyDeleteConfirm,
      destructive: true,
    );
    if (!ok) return;
  }
  await ref.read(toyDaoProvider).deleteEvent(e.event.id);
}

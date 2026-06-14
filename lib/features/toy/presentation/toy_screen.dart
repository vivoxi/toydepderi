import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/database/app_database.dart';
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
    final toy = ref.watch(activeToyProvider).valueOrNull;
    final eventsAsync = ref.watch(toyEventsProvider);
    final totalGuests = ref.watch(toyTotalGuestsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            const Text('Toý', style: AppTextStyles.title),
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
                    label: 'Jemi myhman',
                    value: '$totalGuests',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Dabaralar',
                    value: '${eventsAsync.valueOrNull?.length ?? 0}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Dabaralar', style: AppTextStyles.bodyStrong),
                InkWell(
                  onTap: toy == null
                      ? null
                      : () => _openAddSheet(context, ref, toy.id),
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                        SizedBox(width: 4),
                        Text('Dabara goş',
                            style:
                                TextStyle(fontSize: 13, color: AppColors.primary)),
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
                child: Text('Ýalňyşlyk: $e',
                    style: const TextStyle(color: AppColors.text3)),
              ),
              data: (events) {
                if (events.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Entek dabara ýok.',
                        style: TextStyle(color: AppColors.text3)),
                  );
                }
                return Column(
                  children: [
                    for (final e in events) _EventTile(item: e),
                  ],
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
  const _EventTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final EventRow e = item.event;
    final parts = <String>[
      if (e.scheduledDate != null) DateFormat('d MMM').format(e.scheduledDate!),
      if (e.venue != null && e.venue!.isNotEmpty) e.venue!,
    ];
    final subtitle = parts.join(' · ');

    return Container(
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
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.text3)),
                ],
              ],
            ),
          ),
          Text('${item.headcount}',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text2)),
        ],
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
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Täze dabara', style: AppTextStyles.bodyStrong),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Dabaranyň ady'),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: DialogPrimaryButton(label: 'Goş', onPressed: _save),
          ),
        ],
      ),
    );
  }
}

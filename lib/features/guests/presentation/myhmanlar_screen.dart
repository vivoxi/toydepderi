import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/data/toy_dao.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// Myhmanlar — the guest×event matrix (make-or-break screen #1).
class MyhmanlarScreen extends ConsumerStatefulWidget {
  const MyhmanlarScreen({super.key});

  @override
  ConsumerState<MyhmanlarScreen> createState() => _MyhmanlarScreenState();
}

class _MyhmanlarScreenState extends ConsumerState<MyhmanlarScreen> {
  String _query = '';

  static const double _cellWidth = 34;

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(toyEventsProvider).valueOrNull ?? const [];
    final people = ref.watch(peopleProvider).valueOrNull ?? const [];
    final invited = ref.watch(invitedKeysProvider).valueOrNull ?? const {};

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? people
        : people
            .where((p) =>
                p.fullName.toLowerCase().contains(q) ||
                (p.relation?.toLowerCase().contains(q) ?? false))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPerson(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text('Adam goş', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Myhmanlar', style: AppTextStyles.title),
            ),

            // Per-event headcount chips
            if (events.isNotEmpty)
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: events.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => _HeadcountChip(item: events[i]),
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'At ýa-da garyndaşlyk gözle…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                ),
              ),
            ),

            // Column header (event abbreviations)
            _ColumnHeader(events: events, cellWidth: _cellWidth),

            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text('Entek myhman ýok.',
                          style: TextStyle(color: AppColors.text3)),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(
                          height: 1, color: AppColors.divider),
                      itemBuilder: (_, i) => _PersonRow(
                        person: filtered[i],
                        events: events,
                        invited: invited,
                        cellWidth: _cellWidth,
                        onToggle: (eventId) => ref
                            .read(guestDaoProvider)
                            .toggleInvitation(
                                eventId: eventId, personId: filtered[i].id),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addPerson(BuildContext context) async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;
    final nameCtrl = TextEditingController();
    final relationCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Täze adam'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Ady'),
            ),
            TextField(
              controller: relationCtrl,
              decoration: const InputDecoration(
                  labelText: 'Garyndaşlygy (garyndaş, goňşy…)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Goýbolsun')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Goş')),
        ],
      ),
    );

    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await ref.read(guestDaoProvider).addPerson(
            householdId: toy.householdId,
            fullName: nameCtrl.text.trim(),
            relation: relationCtrl.text.trim().isEmpty
                ? null
                : relationCtrl.text.trim(),
          );
    }
  }
}

String _abbrev(String name) =>
    name.length >= 2 ? name.substring(0, 2) : name;

class _HeadcountChip extends StatelessWidget {
  final EventWithHeadcount item;
  const _HeadcountChip({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item.event.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.text3)),
          const SizedBox(height: 2),
          Text('${item.headcount}',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
        ],
      ),
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  final List<EventWithHeadcount> events;
  final double cellWidth;
  const _ColumnHeader({required this.events, required this.cellWidth});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      color: AppColors.surface,
      child: Row(
        children: [
          const Expanded(
            child: Text('Maşgala / myhman',
                style: TextStyle(fontSize: 11, color: AppColors.text3)),
          ),
          for (final e in events)
            SizedBox(
              width: cellWidth,
              child: Text(_abbrev(e.event.name),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2)),
            ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final PersonRow person;
  final List<EventWithHeadcount> events;
  final Set<String> invited;
  final double cellWidth;
  final void Function(String eventId) onToggle;

  const _PersonRow({
    required this.person,
    required this.events,
    required this.invited,
    required this.cellWidth,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(person.fullName,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text)),
                if (person.relation != null && person.relation!.isNotEmpty)
                  Text(person.relation!,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.text3)),
              ],
            ),
          ),
          for (final e in events)
            SizedBox(
              width: cellWidth,
              child: IconButton(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                onPressed: () => onToggle(e.event.id),
                icon: Icon(
                  invited.contains('${e.event.id}|${person.id}')
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 22,
                  color: invited.contains('${e.event.id}|${person.id}')
                      ? AppColors.primary
                      : AppColors.divider,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

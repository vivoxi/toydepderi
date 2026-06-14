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
    final sizes = ref.watch(invitationPartySizesProvider).valueOrNull ??
        const <String, int>{};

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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Text('Myhmanlar', style: AppTextStyles.title),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _bulkAddPeople,
                    icon: const Icon(Icons.playlist_add_rounded, size: 20),
                    label: const Text('Birbada goş'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary),
                  ),
                ],
              ),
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
                        sizes: sizes,
                        cellWidth: _cellWidth,
                        onToggle: (eventId) => ref
                            .read(guestDaoProvider)
                            .toggleInvitation(
                                eventId: eventId, personId: filtered[i].id),
                        onLongPress: (eventId) =>
                            _editPartySize(eventId, filtered[i].id),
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

  /// Long-press on a matrix cell: ensure the person is invited, then let the
  /// user set how many attend that event.
  Future<void> _editPartySize(String eventId, String personId) async {
    final key = '$eventId|$personId';
    final dao = ref.read(guestDaoProvider);
    var current = (ref.read(invitationPartySizesProvider).valueOrNull ??
        const <String, int>{})[key];
    if (current == null) {
      await dao.toggleInvitation(eventId: eventId, personId: personId);
      current = 1;
    }
    if (!mounted) return;
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PartySizeSheet(initial: current!),
    );
    if (result != null && result >= 1) {
      await dao.setPartySize(
          eventId: eventId, personId: personId, partySize: result);
    }
  }

  Future<void> _bulkAddPeople() async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final ctrl = TextEditingController();
    final names = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Birbada adam goş', style: AppTextStyles.bodyStrong),
              const SizedBox(height: 4),
              const Text('Her setirde bir at ýazyň.',
                  style: TextStyle(fontSize: 12, color: AppColors.text3)),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                autofocus: true,
                minLines: 4,
                maxLines: 8,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Myrat kaka\nAman aga\n…',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.split('\n')),
                  child: const Text('Goş'),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (names == null) return;
    final added = await ref
        .read(guestDaoProvider)
        .addPeople(householdId: toy.householdId, names: names);
    if (added > 0) {
      messenger.showSnackBar(SnackBar(content: Text('$added adam goşuldy')));
    }
  }
}

class _PartySizeSheet extends StatefulWidget {
  final int initial;
  const _PartySizeSheet({required this.initial});

  @override
  State<_PartySizeSheet> createState() => _PartySizeSheetState();
}

class _PartySizeSheetState extends State<_PartySizeSheet> {
  late int _size = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Näçe adam?', style: AppTextStyles.bodyStrong),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _size > 1 ? () => setState(() => _size--) : null,
                icon: const Icon(Icons.remove_circle_outline, size: 32),
                color: AppColors.primary,
              ),
              SizedBox(
                width: 64,
                child: Text('$_size',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                onPressed: () => setState(() => _size++),
                icon: const Icon(Icons.add_circle_outline, size: 32),
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, _size),
              child: const Text('Sakla'),
            ),
          ),
        ],
      ),
    );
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
  final Map<String, int> sizes;
  final double cellWidth;
  final void Function(String eventId) onToggle;
  final void Function(String eventId) onLongPress;

  const _PersonRow({
    required this.person,
    required this.events,
    required this.sizes,
    required this.cellWidth,
    required this.onToggle,
    required this.onLongPress,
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
            _Cell(
              width: cellWidth,
              size: sizes['${e.event.id}|${person.id}'],
              onTap: () => onToggle(e.event.id),
              onLongPress: () => onLongPress(e.event.id),
            ),
        ],
      ),
    );
  }
}

/// One matrix cell: tap to invite/uninvite, long-press to set party size.
/// `size` is null when not invited; the count badge shows when size > 1.
class _Cell extends StatelessWidget {
  final double width;
  final int? size;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _Cell({
    required this.width,
    required this.size,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final Widget mark;
    if (size == null) {
      mark = const Icon(Icons.circle_outlined,
          size: 22, color: AppColors.divider);
    } else if (size == 1) {
      mark = const Icon(Icons.check_circle_rounded,
          size: 22, color: AppColors.primary);
    } else {
      mark = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: Text('$size',
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
      );
    }
    return SizedBox(
      width: width,
      height: 40,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Center(child: mark),
      ),
    );
  }
}

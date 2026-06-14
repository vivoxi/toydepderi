import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/gifts/presentation/batch_gift_controller.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/gifts/presentation/person_match.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

const _itemPresets = ['haly', 'altyn', 'lybas', 'janly'];

/// Full-screen sequential gift entry. Sticky header (direction-aware occasion +
/// date + currency) over a lean per-row form that commits each gift instantly
/// into a growing session list.
class BatchGiftScreen extends ConsumerStatefulWidget {
  final String initialDirection;
  const BatchGiftScreen({super.key, required this.initialDirection});

  @override
  ConsumerState<BatchGiftScreen> createState() => _BatchGiftScreenState();
}

class _BatchGiftScreenState extends ConsumerState<BatchGiftScreen> {
  late final _provider = batchGiftControllerProvider(widget.initialDirection);

  final _nameCtrl = TextEditingController();
  final _cashCtrl = TextEditingController();
  final _occasionCtrl = TextEditingController();
  final _personFocus = FocusNode();
  String? _selectedPersonId;
  final _items = <String>{};
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cashCtrl.dispose();
    _occasionCtrl.dispose();
    _personFocus.dispose();
    super.dispose();
  }

  int _parseCash() {
    final raw = _cashCtrl.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) return 0;
    return ((double.tryParse(raw) ?? 0) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(_provider);
    final ctrl = ref.read(_provider.notifier);
    final people = ref.watch(peopleProvider).valueOrNull ?? const [];
    final events = ref.watch(toyEventsProvider).valueOrNull ?? const [];
    final recentTypes =
        ref.watch(recentItemTypesProvider).valueOrNull ?? const [];
    final isReceived = state.direction == 'received';

    final typed = _nameCtrl.text.trim();
    final dup = _selectedPersonId == null ? likelyDuplicate(typed, people) : null;
    final willCreate = _selectedPersonId == null &&
        typed.isNotEmpty &&
        exactMatch(typed, people) == null;

    final extraChips =
        recentTypes.where((t) => !_itemPresets.contains(t)).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(
        title:
            Text(isReceived ? l10n.batchTitleReceived : l10n.batchTitleGiven),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Sticky header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                          value: 'received',
                          label: Text(l10n.batchDirReceived)),
                      ButtonSegment(
                          value: 'given', label: Text(l10n.batchDirGiven)),
                    ],
                    selected: {state.direction},
                    onSelectionChanged: (s) => ctrl.setDirection(s.first),
                  ),
                  const SizedBox(height: 10),
                  if (isReceived)
                    DropdownButtonFormField<String>(
                      initialValue: state.eventId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.batchEvent,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        for (final e in events)
                          DropdownMenuItem(
                              value: e.event.id, child: Text(e.event.name)),
                      ],
                      onChanged: ctrl.setEventId,
                    )
                  else
                    TextField(
                      controller: _occasionCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.batchOccasion,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: ctrl.setOccasion,
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(ctrl, state.date),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.batchDate,
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                            child: Text(
                                DateFormat('d MMM yyyy').format(state.date)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ToggleButtons(
                        isSelected: [
                          state.currency == 'TMT',
                          state.currency == 'USD'
                        ],
                        borderRadius: BorderRadius.circular(8),
                        constraints:
                            const BoxConstraints(minHeight: 48, minWidth: 52),
                        onPressed: (i) =>
                            ctrl.setCurrency(i == 0 ? 'TMT' : 'USD'),
                        children: const [Text('TMT'), Text('USD')],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Per-row add ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    focusNode: _personFocus,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.batchPerson,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() => _selectedPersonId = null),
                  ),
                  // Typeahead suggestions (max 3) when typing an unselected name.
                  if (typed.isNotEmpty && _selectedPersonId == null)
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final p in people
                            .where((p) => p.fullName
                                .toLowerCase()
                                .contains(typed.toLowerCase()))
                            .take(3))
                          ActionChip(
                            label: Text(p.fullName),
                            onPressed: () => setState(() {
                              _selectedPersonId = p.id;
                              _nameCtrl.text = p.fullName;
                            }),
                          ),
                      ],
                    ),
                  if (dup != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.batchDuplicateWarn(dup.fullName),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  if (willCreate)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Chip(
                        label: Text(l10n.batchNewPerson),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: AppColors.surfaceSoft,
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _cashCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.batchCash,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 0,
                    children: [
                      for (final item in [..._itemPresets, ...extraChips])
                        FilterChip(
                          label: Text(item),
                          selected: _items.contains(item),
                          onSelected: (sel) => setState(() {
                            sel ? _items.add(item) : _items.remove(item);
                          }),
                        ),
                      ActionChip(
                        label: Text(l10n.batchAddCustomItem),
                        onPressed: _addCustomItem,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : () => _save(ctrl),
                      child: Text(l10n.batchSave),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Tally + session list ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                _tallyLine(l10n, state),
                style: const TextStyle(fontSize: 12, color: AppColors.text3),
              ),
            ),
            Expanded(
              child: state.session.isEmpty
                  ? Center(
                      child: Text(l10n.batchSessionEmpty,
                          style: const TextStyle(color: AppColors.text3)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: state.session.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final e = state.session[i];
                        return ListTile(
                          dense: true,
                          tileColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(e.personName),
                          subtitle: Text(_entryLine(e)),
                          trailing: IconButton(
                            icon: const Icon(Icons.undo_rounded, size: 20),
                            tooltip: l10n.batchUndo,
                            onPressed: () => ctrl.undo(e.giftId),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _tallyLine(AppLocalizations l10n, BatchGiftState state) {
    final totals = state.totalsByCurrency.entries
        .map((t) =>
            '${(t.value / 100).toStringAsFixed(t.value % 100 == 0 ? 0 : 1)} ${t.key}')
        .join(' · ');
    final count = l10n.batchTally(state.count);
    return totals.isEmpty ? count : '$count · $totals';
  }

  String _entryLine(BatchEntry e) {
    final parts = <String>[
      if (e.cashAmount > 0)
        '${(e.cashAmount / 100).toStringAsFixed(e.cashAmount % 100 == 0 ? 0 : 1)} ${e.currency}',
      ...e.itemLabels,
    ];
    return parts.join(' · ');
  }

  Future<void> _pickDate(BatchGiftController ctrl, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) ctrl.setDate(picked);
  }

  Future<void> _addCustomItem() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    final t = value?.trim() ?? '';
    if (t.isNotEmpty) setState(() => _items.add(t));
  }

  Future<void> _save(BatchGiftController ctrl) async {
    if (_selectedPersonId == null && _nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await ctrl.commit(
        personId: _selectedPersonId,
        name: _nameCtrl.text,
        cashAmount: _parseCash(),
        items: [for (final t in _items) (type: t, qty: 1)],
      );
      _nameCtrl.clear();
      _cashCtrl.clear();
      setState(() {
        _selectedPersonId = null;
        _items.clear();
      });
      _personFocus.requestFocus();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

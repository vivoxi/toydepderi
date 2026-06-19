import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/gifts/presentation/batch_gift_controller.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/gifts/presentation/person_match.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

const _itemPresets = ['haly', 'altyn', 'lybas', 'janly'];

// Festive accents layered on top of the app's emerald system.
const _gold = AppColors.warning; // #F1C94C
const _goldDeep = Color(0xFFE8A230);
const _goldOn = AppColors.warningOn; // #8C6D0B

/// Full-screen sequential gift entry — "festive premium ledger". A dark-emerald
/// gradient hero carries the title + direction; one floating form card holds the
/// sticky context (occasion/date/currency) and the lean per-row add; gifts pile
/// up below as soft cards with a gold running tally.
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
      backgroundColor: AppColors.surfaceWarm,
      body: Column(
        children: [
          _hero(l10n, state, ctrl, isReceived),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _formCard(l10n, state, ctrl, events, isReceived, people, typed,
                    dup, willCreate, extraChips),
                const SizedBox(height: 18),
                if (state.session.isNotEmpty) _tally(l10n, state),
                const SizedBox(height: 10),
                if (state.session.isEmpty)
                  _emptyState(l10n)
                else
                  for (var i = 0; i < state.session.length; i++)
                    _sessionCard(state.session[i], ctrl, l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Hero ──────────────────────────────────────────────────────────────────

  Widget _hero(AppLocalizations l10n, BatchGiftState state,
      BatchGiftController ctrl, bool isReceived) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkGradientStart, AppColors.darkGradientEnd],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.onDark),
                  ),
                  Expanded(
                    child: Text(
                      isReceived
                          ? l10n.batchTitleReceived
                          : l10n.batchTitleGiven,
                      style: GoogleFonts.fraunces(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onDark,
                        height: 1.05,
                      ),
                    ),
                  ),
                  const Icon(Icons.celebration_rounded,
                      color: _gold, size: 22),
                  const SizedBox(width: 4),
                ],
              ),
              const SizedBox(height: 14),
              _directionToggle(l10n, state, ctrl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _directionToggle(
      AppLocalizations l10n, BatchGiftState state, BatchGiftController ctrl) {
    Widget seg(String value, String label) {
      final on = state.direction == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => ctrl.setDirection(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: on ? _gold : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
              boxShadow: on
                  ? [
                      BoxShadow(
                        color: _gold.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: on ? _goldOn : AppColors.onDark2,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.onDarkTint,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          seg('received', l10n.batchDirReceived),
          seg('given', l10n.batchDirGiven),
        ],
      ),
    );
  }

  // ── Form card ───────────────────────────────────────────────────────────

  Widget _formCard(
    AppLocalizations l10n,
    BatchGiftState state,
    BatchGiftController ctrl,
    List events,
    bool isReceived,
    List people,
    String typed,
    dynamic dup,
    bool willCreate,
    List<String> extraChips,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Occasion / event (direction-aware).
          if (isReceived)
            _pillField(
              icon: Icons.event_rounded,
              label: l10n.batchEvent,
              value: _eventName(events, state.eventId),
              onTap: () => _pickEvent(l10n, events, ctrl),
            )
          else
            _occasionField(l10n, ctrl),
          const SizedBox(height: 10),
          // Date + currency.
          Row(
            children: [
              Expanded(
                child: _pillField(
                  icon: Icons.calendar_today_rounded,
                  label: l10n.batchDate,
                  value: DateFormat('d MMM yyyy').format(state.date),
                  onTap: () => _pickDate(ctrl, state.date),
                ),
              ),
              const SizedBox(width: 10),
              _currencyToggle(state, ctrl),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: _Dashed(),
          ),
          // Person.
          _fieldLabel(l10n.batchPerson),
          const SizedBox(height: 6),
          _softField(
            child: TextField(
              controller: _nameCtrl,
              focusNode: _personFocus,
              textCapitalization: TextCapitalization.words,
              decoration: _bareInput('Adyny ýaz…'),
              onChanged: (_) => setState(() => _selectedPersonId = null),
            ),
          ),
          if (typed.isNotEmpty && _selectedPersonId == null)
            _suggestions(people, typed),
          if (dup != null)
            _hint(l10n.batchDuplicateWarn(dup.fullName),
                color: _goldDeep, icon: Icons.info_rounded),
          if (willCreate)
            _hint(l10n.batchNewPerson,
                color: AppColors.primaryDeep, icon: Icons.person_add_rounded),
          const SizedBox(height: 12),
          // Cash.
          _fieldLabel(l10n.batchCash),
          const SizedBox(height: 6),
          _softField(
            child: TextField(
              controller: _cashCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
              ],
              decoration: _bareInput('0'),
            ),
          ),
          const SizedBox(height: 12),
          _fieldLabel(l10n.batchItems),
          const SizedBox(height: 8),
          _chips(l10n, extraChips),
          const SizedBox(height: 16),
          _saveButton(l10n, ctrl),
        ],
      ),
    );
  }

  Widget _saveButton(AppLocalizations l10n, BatchGiftController ctrl) {
    return GestureDetector(
      onTap: _saving ? null : () => _save(ctrl),
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDeep],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              l10n.batchSave,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Field building blocks ─────────────────────────────────────────────────

  Widget _fieldLabel(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: AppColors.text3,
        ),
      );

  Widget _softField({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: child,
      );

  InputDecoration _bareInput(String hint) => InputDecoration(
        isCollapsed: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: InputBorder.none,
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.text3),
      );

  Widget _pillField({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.primaryDeep),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text3)),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text),
                  ),
                ],
              ),
            ),
            const Icon(Icons.expand_more_rounded,
                size: 18, color: AppColors.text3),
          ],
        ),
      ),
    );
  }

  Widget _occasionField(AppLocalizations l10n, BatchGiftController ctrl) {
    return _softField(
      child: Row(
        children: [
          const Icon(Icons.local_florist_rounded,
              size: 17, color: AppColors.primaryDeep),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _occasionCtrl,
              decoration: _bareInput(l10n.batchOccasion),
              onChanged: ctrl.setOccasion,
            ),
          ),
        ],
      ),
    );
  }

  Widget _currencyToggle(BatchGiftState state, BatchGiftController ctrl) {
    Widget seg(String c) {
      final on = state.currency == c;
      return GestureDetector(
        onTap: () => ctrl.setCurrency(c),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: on ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            c,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: on ? Colors.white : AppColors.text2,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(children: [seg('TMT'), seg('USD')]),
    );
  }

  Widget _suggestions(List people, String typed) {
    final matches = people
        .where((p) => p.fullName.toLowerCase().contains(typed.toLowerCase()))
        .take(3)
        .toList();
    if (matches.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final p in matches)
            GestureDetector(
              onTap: () => setState(() {
                _selectedPersonId = p.id;
                _nameCtrl.text = p.fullName;
              }),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_rounded,
                        size: 14, color: AppColors.primaryDeep),
                    const SizedBox(width: 5),
                    Text(p.fullName,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDeep)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _hint(String text, {required Color color, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: color)),
          ),
        ],
      ),
    );
  }

  Widget _chips(AppLocalizations l10n, List<String> extraChips) {
    Widget chip(String item) {
      final on = _items.contains(item);
      return GestureDetector(
        onTap: () => setState(() {
          on ? _items.remove(item) : _items.add(item);
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: on ? AppColors.primary : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: on ? AppColors.primary : AppColors.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (on) ...[
                const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(item,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: on ? Colors.white : AppColors.text)),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in [..._itemPresets, ...extraChips]) chip(item),
        GestureDetector(
          onTap: _addCustomItem,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: _goldDeep.withValues(alpha: 0.5), width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, size: 15, color: _goldDeep),
                const SizedBox(width: 3),
                Text(l10n.batchAddCustomItem.replaceAll('+ ', ''),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _goldDeep)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Tally + session ───────────────────────────────────────────────────────

  Widget _tally(AppLocalizations l10n, BatchGiftState state) {
    final totals = state.totalsByCurrency.entries
        .map((t) =>
            '${_money(t.value)} ${t.key}')
        .join('  ·  ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          _gold.withValues(alpha: 0.22),
          _gold.withValues(alpha: 0.10),
        ]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gold.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard_rounded, size: 18, color: _goldOn),
          const SizedBox(width: 10),
          Text(l10n.batchTally(state.count),
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _goldOn)),
          const Spacer(),
          if (totals.isNotEmpty)
            Text(totals,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _goldOn)),
        ],
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(
        children: [
          Icon(Icons.card_giftcard_rounded,
              size: 40, color: AppColors.text3.withValues(alpha: 0.5)),
          const SizedBox(height: 10),
          Text(l10n.batchSessionEmpty,
              style: const TextStyle(color: AppColors.text3, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _sessionCard(
      BatchEntry e, BatchGiftController ctrl, AppLocalizations l10n) {
    final tones = AppColors.avatarTones[e.personName.length %
        AppColors.avatarTones.length];
    final sub = <String>[
      if (e.cashAmount > 0) '${_money(e.cashAmount)} ${e.currency}',
      ...e.itemLabels,
    ].join('  ·  ');

    return TweenAnimationBuilder<double>(
      key: ValueKey(e.giftId),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 12), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: tones),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(_initials(e.personName),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.personName,
                      style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text)),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryDeep)),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.undo_rounded,
                  size: 19, color: AppColors.text3),
              tooltip: l10n.batchUndo,
              onPressed: () => ctrl.undo(e.giftId),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers / actions ─────────────────────────────────────────────────────

  String _money(int cents) =>
      (cents / 100).toStringAsFixed(cents % 100 == 0 ? 0 : 1);

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts[1].characters.first)
        .toUpperCase();
  }

  String _eventName(List events, String? id) {
    if (id == null) return '—';
    for (final e in events) {
      if (e.event.id == id) return e.event.name as String;
    }
    return '—';
  }

  Future<void> _pickEvent(
      AppLocalizations l10n, List events, BatchGiftController ctrl) async {
    FocusScope.of(context).unfocus();
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.batchEvent,
                    style: GoogleFonts.fraunces(
                        fontSize: 19, fontWeight: FontWeight.w600)),
              ),
            ),
            for (final e in events)
              ListTile(
                leading: const Icon(Icons.event_rounded,
                    color: AppColors.primaryDeep),
                title: Text(e.event.name as String,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  ctrl.setEventId(e.event.id as String);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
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
        title: const Text('Zat'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'serwiz, çäýnek…'),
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

/// A thin dashed divider used inside the form card.
class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(
        builder: (context, c) {
          const dash = 5.0, gap = 5.0;
          final count = (c.maxWidth / (dash + gap)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              count,
              (_) => Container(
                width: dash,
                height: 1,
                color: AppColors.divider,
              ),
            ),
          );
        },
      ),
    );
  }
}

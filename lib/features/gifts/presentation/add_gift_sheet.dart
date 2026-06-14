import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

const _itemPresets = ['haly', 'janly', 'altyn', 'lybas'];

/// Bottom sheet to add one gift (cash + item chips). [direction] is 'received'
/// or 'given'. A fuller sequential batch-entry flow comes later.
class AddGiftSheet extends ConsumerStatefulWidget {
  final String direction;
  const AddGiftSheet({super.key, required this.direction});

  @override
  ConsumerState<AddGiftSheet> createState() => _AddGiftSheetState();
}

class _AddGiftSheetState extends ConsumerState<AddGiftSheet> {
  String? _personId;
  final _newNameCtrl = TextEditingController();
  final _cashCtrl = TextEditingController();
  final _occasionCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _currency = 'TMT';
  final _items = <String>{};
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _newNameCtrl.dispose();
    _cashCtrl.dispose();
    _occasionCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  bool get _isGiven => widget.direction == 'given';

  @override
  Widget build(BuildContext context) {
    final people = ref.watch(peopleProvider).valueOrNull ?? const [];

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(_isGiven ? 'Berlen sowgat' : 'Alnan sowgat',
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),

            // Person
            if (people.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _personId,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Adam', border: OutlineInputBorder()),
                items: [
                  for (final p in people)
                    DropdownMenuItem(value: p.id, child: Text(p.fullName)),
                ],
                onChanged: (v) => setState(() => _personId = v),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _newNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'ýa-da täze adam ady',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Cash + currency
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cashCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Pul', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                ToggleButtons(
                  isSelected: [_currency == 'TMT', _currency == 'USD'],
                  borderRadius: BorderRadius.circular(8),
                  constraints: const BoxConstraints(minHeight: 48, minWidth: 56),
                  onPressed: (i) =>
                      setState(() => _currency = i == 0 ? 'TMT' : 'USD'),
                  children: const [Text('TMT'), Text('USD')],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Item chips
            const Text('Zatlar', style: TextStyle(color: AppColors.text3)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final item in _itemPresets)
                  FilterChip(
                    label: Text(item),
                    selected: _items.contains(item),
                    onSelected: (sel) => setState(() {
                      sel ? _items.add(item) : _items.remove(item);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isGiven)
              TextField(
                controller: _occasionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sebäp (kimiň toýy…)',
                  border: OutlineInputBorder(),
                ),
              ),
            if (_isGiven) const SizedBox(height: 12),

            // Date
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Sene', border: OutlineInputBorder()),
                child: Text(DateFormat('d MMM yyyy').format(_date)),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                  labelText: 'Bellik', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Ýatda sakla'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  int _parseCash() {
    final raw = _cashCtrl.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) return 0;
    final value = double.tryParse(raw) ?? 0;
    return (value * 100).round();
  }

  Future<void> _save() async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;

    setState(() => _saving = true);
    try {
      var personId = _personId;
      final newName = _newNameCtrl.text.trim();
      if (newName.isNotEmpty) {
        personId = await ref
            .read(guestDaoProvider)
            .addPerson(householdId: toy.householdId, fullName: newName);
      }
      if (personId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Adam saýlaň ýa-da at ýazyň')));
          setState(() => _saving = false);
        }
        return;
      }

      await ref.read(giftDaoProvider).addGift(
            personId: personId,
            direction: widget.direction,
            occasion: _isGiven && _occasionCtrl.text.trim().isNotEmpty
                ? _occasionCtrl.text.trim()
                : null,
            cashAmount: _parseCash(),
            currency: _currency,
            date: _date,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
            items: [for (final t in _items) (type: t, qty: 1)],
          );

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

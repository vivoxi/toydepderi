import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/features/budget/presentation/budget_providers.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// Bottom sheet to record a toý-financing loan (money borrowed from a friend or
/// relative to fund the wedding). Picks or quick-adds the lender, captures the
/// amount, currency, date taken, optional due date and note.
class AddLoanSheet extends ConsumerStatefulWidget {
  const AddLoanSheet({super.key});

  @override
  ConsumerState<AddLoanSheet> createState() => _AddLoanSheetState();
}

class _AddLoanSheetState extends ConsumerState<AddLoanSheet> {
  String? _personId;
  final _newNameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _currency = 'TMT';
  DateTime _dateTaken = DateTime.now();
  DateTime? _dueDate;
  bool _saving = false;

  @override
  void dispose() {
    _newNameCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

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
            const Text('Täze karz',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),

            // Lender
            if (people.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _personId,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Kimden', border: OutlineInputBorder()),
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

            // Amount + currency
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Mukdar', border: OutlineInputBorder()),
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
            const SizedBox(height: 12),

            // Date taken
            InkWell(
              onTap: _pickDateTaken,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Alnan senesi', border: OutlineInputBorder()),
                child: Text(DateFormat('d MMM yyyy').format(_dateTaken)),
              ),
            ),
            const SizedBox(height: 12),

            // Due date (optional)
            InkWell(
              onTap: _pickDueDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Gaýtarmaly senesi (islege görä)',
                    border: OutlineInputBorder()),
                child: Text(
                  _dueDate == null
                      ? 'Ýok'
                      : DateFormat('d MMM yyyy').format(_dueDate!),
                  style: TextStyle(
                      color: _dueDate == null ? AppColors.text3 : null),
                ),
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

  Future<void> _pickDateTaken() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateTaken,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dateTaken = picked);
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? _dateTaken,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;

    final cents = tryParseMoneyToCents(_amountCtrl.text);
    if (cents == null || cents <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Mukdary ýazyň')));
      return;
    }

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

      await ref.read(loanDaoProvider).addLoan(
            toyId: toy.id,
            personId: personId,
            amount: cents,
            currency: _currency,
            dateTaken: _dateTaken,
            dueDate: _dueDate,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          );

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

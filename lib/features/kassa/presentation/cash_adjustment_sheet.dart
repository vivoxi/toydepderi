import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';

/// Bottom-sheet form to record a manual cash movement (cash in / cash out).
/// Writes a single `cash_adjustments` row in TMT.
Future<void> showCashAdjustmentSheet(
  BuildContext context,
  WidgetRef ref, {
  bool initialIn = true,
  CashAdjustmentRow? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _CashAdjustmentForm(initialIn: initialIn, existing: existing),
    ),
  );
}

class _CashAdjustmentForm extends ConsumerStatefulWidget {
  final bool initialIn;
  final CashAdjustmentRow? existing;

  const _CashAdjustmentForm({
    required this.initialIn,
    this.existing,
  });

  @override
  ConsumerState<_CashAdjustmentForm> createState() =>
      _CashAdjustmentFormState();
}

class _CashAdjustmentFormState extends ConsumerState<_CashAdjustmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late final RecordAttachmentController _attachmentController;
  static final _dateFmt = DateFormat('dd.MM.yyyy');

  late bool _isIn;
  late DateTime _date;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _attachmentController = RecordAttachmentController(
      ref.read(recordAttachmentServiceProvider),
    );
    final existing = widget.existing;
    _isIn = existing?.direction == 'in' || existing == null && widget.initialIn;
    _date = existing?.adjustmentDate ?? DateTime.now();
    if (existing != null) {
      _amountController.text = centsToInputText(existing.amountTmt);
      _noteController.text = existing.note ?? '';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _attachmentController.load('cash_adjustment', existing.id);
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _attachmentController.dispose();
    super.dispose();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // New cash adjustments count toward the combined Free transaction cap.
    if (widget.existing == null && !ref.read(canAddTransactionProvider)) {
      final l = AppLocalizations.of(context)!;
      await showUpgradeSheet(context, ref, reason: l.upgradeFreeLimitReached);
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final amount = tryParseMoneyToCents(_amountController.text) ?? 0;
    final existing = widget.existing;
    final id = existing?.id ?? const Uuid().v4();
    await ref.read(kassaDaoProvider).upsert(
          CashAdjustmentsCompanion(
            id: Value(id),
            direction: Value(_isIn ? 'in' : 'out'),
            rate: const Value(1.0),
            amountTmt: Value(amount),
            amountUsd: const Value(0),
            adjustmentDate: Value(_date),
            note: Value(_noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim()),
            createdAt: Value(existing?.createdAt ?? now),
            updatedAt: Value(now),
          ),
        );
    await _attachmentController.save('cash_adjustment', id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                HspSegmented<bool>(
                  value: _isIn,
                  options: [
                    (true, l.adjustmentInLabel),
                    (false, l.adjustmentOutLabel),
                  ],
                  onChanged: (v) => setState(() => _isIn = v),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                    suffixText: ' TMT',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [DecimalTextInputFormatter(decimalRange: 2)],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return l.fieldRequired;
                    final n = double.tryParse(v);
                    if (n == null || n <= 0) return l.amountMustBePositive;
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_rounded,
                      size: 18, color: AppColors.text3),
                  title: Text(_dateFmt.format(_date)),
                  onTap: _pickDate,
                ),
                TextFormField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    hintText: l.note,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                RecordAttachmentField(
                  controller: _attachmentController,
                  compact: true,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(l.save),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

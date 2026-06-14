import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payment_save_flow.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';

/// Settles an open debt without moving cash — goods given in repayment, or a
/// debt forgiven. Creates an ordinary payment with a non-cash method, so the
/// existing allocation engine reduces the balance; the kassa stays untouched.
/// [openReceivable]/[openPayable] are the contact's open balances in the
/// display currency (cents); at least one must be > 0.
Future<void> showNonCashSettlementSheet(
  BuildContext context,
  WidgetRef ref, {
  required String contactId,
  required int openReceivable,
  required int openPayable,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
      child: _NonCashSettlementForm(
        contactId: contactId,
        openReceivable: openReceivable,
        openPayable: openPayable,
      ),
    ),
  );
}

class _NonCashSettlementForm extends ConsumerStatefulWidget {
  final String contactId;
  final int openReceivable;
  final int openPayable;

  const _NonCashSettlementForm({
    required this.contactId,
    required this.openReceivable,
    required this.openPayable,
  });

  @override
  ConsumerState<_NonCashSettlementForm> createState() =>
      _NonCashSettlementFormState();
}

class _NonCashSettlementFormState
    extends ConsumerState<_NonCashSettlementForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late final RecordAttachmentController _attachmentController;
  static final _dateFmt = DateFormat('dd.MM.yyyy');

  /// true → settling the contact's debt to me (their algy, payment received);
  /// false → settling my debt to them (my bergi, payment sent).
  late bool _settlingReceivable;
  PaymentMethod _method = PaymentMethod.goods;
  DateTime _date = DateTime.now();
  bool _saving = false;

  bool get _hasReceivable => widget.openReceivable > 0;
  bool get _hasPayable => widget.openPayable > 0;
  bool get _bothOpen => _hasReceivable && _hasPayable;

  int get _currentSideOpen =>
      _settlingReceivable ? widget.openReceivable : widget.openPayable;

  @override
  void initState() {
    super.initState();
    _attachmentController = RecordAttachmentController(
      ref.read(recordAttachmentServiceProvider),
    );
    _settlingReceivable = _hasReceivable;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _attachmentController.dispose();
    super.dispose();
  }

  /// Forgiveness defaults to wiping the whole open balance of the chosen side;
  /// the user can lower it for a partial waiver. Goods is a free amount.
  void _prefillForForgiveness() {
    if (_method == PaymentMethod.forgiven) {
      _amountController.text = centsToInputText(_currentSideOpen);
    }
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
    final l = AppLocalizations.of(context)!;
    if (!ref.read(canAddLedgerRecordProvider)) {
      await showUpgradeSheet(context, ref, reason: l.upgradeFreeLimitReached);
      return;
    }
    setState(() => _saving = true);

    final settings = ref.read(settingsProvider);
    final currency = settings.displayCurrency;
    final rate = settings.defaultRate;
    final cur = CurrencyService();
    final amount = tryParseMoneyToCents(_amountController.text) ?? 0;
    final now = DateTime.now();

    final payment = Payment(
      id: const Uuid().v4(),
      contactId: widget.contactId,
      direction: _settlingReceivable
          ? PaymentDirection.received
          : PaymentDirection.sent,
      amount: amount,
      currency: currency,
      rate: rate,
      amountTmt: cur.toTmt(amount, currency, rate),
      amountUsd: cur.toUsd(amount, currency, rate),
      method: _method,
      paymentDate: _date,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: now,
      updatedAt: now,
    );

    final messenger = ScaffoldMessenger.of(context);
    final outcome = await runNewPaymentSaveFlow(
      context: context,
      ref: ref,
      payment: payment,
    );
    if (!mounted) return;

    switch (outcome.status) {
      case PaymentFlowStatus.saved:
        await _attachmentController.save('payment', payment.id);
        if (!mounted) return;
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(l.paymentSaved)));
      case PaymentFlowStatus.failed:
        setState(() => _saving = false);
        messenger.showSnackBar(
          SnackBar(content: Text(l.genericError(outcome.error ?? ''))),
        );
      case PaymentFlowStatus.cancelled:
        setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final currency = ref.watch(settingsProvider).displayCurrency;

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
                const SizedBox(height: 16),
                Text(
                  l.settleOtherWay,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),

                // Which side — only when both directions are open.
                if (_bothOpen) ...[
                  HspSegmented<bool>(
                    value: _settlingReceivable,
                    options: [
                      (true, l.receivableSubtitle),
                      (false, l.payableSubtitle),
                    ],
                    onChanged: (v) => setState(() {
                      _settlingReceivable = v;
                      _prefillForForgiveness();
                    }),
                  ),
                  const SizedBox(height: 12),
                ],

                // How — goods vs forgiven.
                HspSegmented<PaymentMethod>(
                  value: _method,
                  options: [
                    (PaymentMethod.goods, l.methodGoods),
                    (PaymentMethod.forgiven, l.methodForgiven),
                  ],
                  onChanged: (v) => setState(() {
                    _method = v;
                    _prefillForForgiveness();
                  }),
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
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                    suffixText: ' $currency',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [DecimalTextInputFormatter(decimalRange: 4)],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return l.fieldRequired;
                    final n = double.tryParse(v);
                    if (n == null || n <= 0) return l.amountMustBePositive;
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Reassurance: this never touches the cash drawer.
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 16, color: AppColors.text2),
                      const SizedBox(width: 8),
                      Text(
                        l.paymentKassaNoChange,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text2,
                        ),
                      ),
                    ],
                  ),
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

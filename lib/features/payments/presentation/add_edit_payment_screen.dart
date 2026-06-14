import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_source_panel.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance_status.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payment_save_flow.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class AddEditPaymentScreen extends ConsumerStatefulWidget {
  final String? paymentId;
  final String? preselectedContactId;

  /// Optional initial direction from the quick-add sheet ('received' | 'sent').
  final String? initialDirection;
  final String? initialMethod;
  final String? captureId;

  const AddEditPaymentScreen({
    super.key,
    this.paymentId,
    this.preselectedContactId,
    this.initialDirection,
    this.initialMethod,
    this.captureId,
  });

  @override
  ConsumerState<AddEditPaymentScreen> createState() =>
      _AddEditPaymentScreenState();
}

class _AddEditPaymentScreenState extends ConsumerState<AddEditPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _noteController = TextEditingController();
  late final RecordAttachmentController _attachmentController;

  Contact? _selectedContact;
  PaymentDirection _direction = PaymentDirection.received;
  String _currency = 'TMT';
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _paymentDate = DateTime.now();

  /// Currency/rate and payment method live behind an "Advanced" expander so the
  /// common case (cash, TMT) is just direction + contact + amount + date + note.
  /// Auto-expanded when a value is non-default so nothing is hidden on edit.
  bool _showAdvanced = false;

  bool _advancedIsNonDefault() =>
      _currency != 'TMT' || _method != PaymentMethod.cash;

  bool _isSaving = false;
  bool _isLoadingExisting = false;
  bool _isCoreFieldsLocked = false;
  Payment? _existingPayment;

  static final _dateFmt = DateFormat('dd.MM.yyyy');

  @override
  void initState() {
    super.initState();
    _attachmentController = RecordAttachmentController(
      ref.read(recordAttachmentServiceProvider),
    );
    final settings = ref.read(settingsProvider);
    _currency = settings.defaultCurrency;
    _rateController.text = settings.defaultRate.toString();

    if (widget.initialDirection == 'sent') {
      _direction = PaymentDirection.sent;
    } else if (widget.initialDirection == 'received') {
      _direction = PaymentDirection.received;
    }

    final methodName = widget.initialMethod;
    if (methodName != null) {
      final match = PaymentMethod.values
          .where((method) => method.name == methodName)
          .firstOrNull;
      if (match != null) _method = match;
    }
    _showAdvanced = widget.initialMethod != null || _advancedIsNonDefault();

    if (widget.paymentId != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadExistingPayment());
    } else if (widget.captureId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadCaptureSource());
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _noteController.dispose();
    _attachmentController.dispose();
    super.dispose();
  }

  int? get _previewAmountTmt {
    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    final rate = double.tryParse(_rateController.text.trim()) ?? 1.0;
    if (amount == null || amount <= 0 || rate <= 0) return null;

    final amountCents = (amount * 100).round();
    return CurrencyService().toTmt(amountCents, _currency, rate);
  }

  String _kassaEffectTitle(AppLocalizations l) {
    if (!_method.movesKassa) return l.paymentKassaNoChange;

    final amount = _previewAmountTmt;
    if (amount == null) return '${l.kassa} ±0.00 TMT';

    final sign = _direction == PaymentDirection.received ? '+' : '−';
    return '${l.kassa} $sign${CurrencyService().formatAmount(amount, 'TMT')}';
  }

  String _kassaEffectHint(AppLocalizations l) {
    return switch (_method) {
      PaymentMethod.cash => _direction == PaymentDirection.received
          ? l.paymentKassaCashInHint
          : l.paymentKassaCashOutHint,
      PaymentMethod.bank => l.paymentKassaBankHint,
      PaymentMethod.mixed => l.paymentKassaMixedHint,
      // Non-cash settlements (goods given, debt forgiven) never touch the kassa.
      PaymentMethod.goods || PaymentMethod.forgiven => l.paymentKassaNoChange,
    };
  }

  Future<void> _loadExistingPayment() async {
    setState(() => _isLoadingExisting = true);
    final db = ref.read(appDatabaseProvider);
    final row = await (db.select(db.payments)
          ..where((t) => t.id.equals(widget.paymentId!)))
        .getSingleOrNull();

    if (row == null) {
      if (mounted) setState(() => _isLoadingExisting = false);
      return;
    }
    await _attachmentController.load('payment', row.id);

    final credits = await (db.select(db.creditBalances)
          ..where((t) => t.sourcePaymentId.equals(row.id)))
        .get();
    final contacts = await ref.read(contactsDaoProvider).watchAll().first;
    final selectedContact =
        contacts.where((c) => c.id == row.contactId).firstOrNull;

    if (!mounted) return;

    setState(() {
      _existingPayment = Payment(
        id: row.id,
        contactId: row.contactId,
        direction: PaymentDirection.values.byName(row.paymentDirection),
        amount: row.amount,
        currency: row.currency,
        rate: row.rate,
        amountTmt: row.amountTmt,
        amountUsd: row.amountUsd,
        method: PaymentMethod.values.byName(row.method),
        paymentDate: row.paymentDate,
        note: row.note,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
      _selectedContact = selectedContact;
      _direction = PaymentDirection.values.byName(row.paymentDirection);
      _currency = row.currency;
      _method = PaymentMethod.values.byName(row.method);
      _paymentDate = row.paymentDate;
      _amountController.text = centsToInputText(row.amount);
      _rateController.text = row.rate.toStringAsFixed(
        row.rate == row.rate.truncateToDouble() ? 0 : 2,
      );
      _noteController.text = row.note ?? '';
      _isCoreFieldsLocked = _hasConsumedCredits(credits);
      _isLoadingExisting = false;
      _showAdvanced = _advancedIsNonDefault();
    });
  }

  Future<void> _loadCaptureSource() async {
    final capture =
        await ref.read(quickCaptureDaoProvider).getById(widget.captureId!);
    if (!mounted || capture?.note == null || _noteController.text.isNotEmpty) {
      return;
    }
    _noteController.text = capture!.note!;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _paymentDate = picked);
  }

  Future<void> _onSaveTap() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedContact == null) return;

    final l = AppLocalizations.of(context)!;
    if (_existingPayment == null && !ref.read(canAddLedgerRecordProvider)) {
      await showUpgradeSheet(
        context,
        ref,
        reason: l.upgradeFreeLimitReached,
      );
      return;
    }

    setState(() => _isSaving = true);

    final amount = tryParseMoneyToCents(_amountController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 1.0;
    final currencyService = CurrencyService();
    final now = DateTime.now();

    final payment = Payment(
      id: _existingPayment?.id ?? const Uuid().v4(),
      contactId: _selectedContact!.id,
      direction: _direction,
      amount: amount,
      currency: _currency,
      rate: rate,
      amountTmt: currencyService.toTmt(amount, _currency, rate),
      amountUsd: currencyService.toUsd(amount, _currency, rate),
      method: _method,
      paymentDate: _paymentDate,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: _existingPayment?.createdAt ?? now,
      updatedAt: now,
    );

    if (_existingPayment != null) {
      try {
        await ref.read(paymentsDaoProvider).updatePayment(payment);
        await _attachmentController.save('payment', payment.id);
      } on StateError {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.paymentLockedError),
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() => _isSaving = false);
      Navigator.of(context).pop();
      return;
    }

    final outcome = await runNewPaymentSaveFlow(
      context: context,
      ref: ref,
      payment: payment,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    switch (outcome.status) {
      case PaymentFlowStatus.saved:
        await _attachmentController.save('payment', payment.id);
        await _markCaptureDone(payment.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.paymentSaved)));
        Navigator.of(context).pop();
      case PaymentFlowStatus.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.genericError(outcome.error ?? ''))),
        );
      case PaymentFlowStatus.cancelled:
        break;
    }
  }

  Future<void> _markCaptureDone(String paymentId) async {
    final captureId = widget.captureId;
    if (captureId == null || _existingPayment != null) return;
    await ref.read(quickCaptureDaoProvider).markDone(
          captureId,
          linkedRecordId: paymentId,
          linkedRecordType: 'payment',
        );
  }

  bool _hasConsumedCredits(List<CreditBalanceRow> credits) {
    return credits.any(
      (credit) =>
          credit.status != CreditBalanceStatus.open.name ||
          credit.originalAmount != credit.remainingAmount,
    );
  }

  Future<void> _goBack() async {
    if (!await _confirmDiscardIfDirty()) return;
    if (!mounted) return;

    if (context.canPop()) {
      context.pop();
      return;
    }

    final fallbackLocation = widget.preselectedContactId != null
        ? '/app/contacts/${widget.preselectedContactId}'
        : '/app/transactions';
    context.go(fallbackLocation);
  }

  Future<bool> _confirmDiscardIfDirty() async {
    if (_isSaving || !_hasUnsavedChanges) return true;
    final l = AppLocalizations.of(context)!;
    return ConfirmationDialog.show(
      context,
      title: l.discardTitle,
      body: l.discardBody,
      confirmLabel: l.discardConfirm,
      cancelLabel: l.discardCancel,
    );
  }

  bool get _hasUnsavedChanges {
    final amount = _amountController.text.trim();
    final note = _noteController.text.trim();
    final existing = _existingPayment;
    if (existing == null) {
      return amount.isNotEmpty ||
          note.isNotEmpty ||
          _attachmentController.hasChanges ||
          (_selectedContact != null &&
              _selectedContact!.id != widget.preselectedContactId) ||
          _method != PaymentMethod.cash;
    }

    final existingRate = existing.rate.toStringAsFixed(
      existing.rate == existing.rate.truncateToDouble() ? 0 : 2,
    );
    return amount != centsToInputText(existing.amount) ||
        note != (existing.note ?? '') ||
        _attachmentController.hasChanges ||
        _selectedContact?.id != existing.contactId ||
        _direction != existing.direction ||
        _currency != existing.currency ||
        _method != existing.method ||
        _paymentDate != existing.paymentDate ||
        _rateController.text.trim() != existingRate;
  }

  void _showContactPicker(List<Contact> contacts) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        minChildSize: 0.3,
        expand: false,
        builder: (ctx, scrollController) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppLocalizations.of(context)!.selectContact,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: contacts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (_, i) {
                  final c = contacts[i];
                  final isSelected = _selectedContact?.id == c.id;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedContact = c);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primarySoft
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          HspAvatar(
                            name: c.name,
                            size: HspAvatarSize.sm,
                            tone: c.id.hashCode,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              c.name,
                              style: AppTextStyles.bodyStrong,
                            ),
                          ),
                        ],
                      ),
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isEditing = widget.paymentId != null;
    final contactsAsync = ref.watch(allContactsProvider);

    if (_isLoadingExisting) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              _buildAppBar(l, isEditing),
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _goBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                _buildAppBar(l, isEditing),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.captureId != null) ...[
                          CaptureSourcePanel(captureId: widget.captureId!),
                          const SizedBox(height: 16),
                        ],
                        // ── Direction cards ──
                        Row(
                          children: [
                            Expanded(
                              child: _DirectionCard(
                                label: l.directionReceivedLabel,
                                subtitle: l.directionReceivedSubtitle,
                                icon: Icons.call_received_rounded,
                                isSelected:
                                    _direction == PaymentDirection.received,
                                accentColor: AppColors.primaryDeep,
                                iconBg: AppColors.primary,
                                selectedBg: AppColors.primarySoft,
                                locked: _isCoreFieldsLocked,
                                onTap: () => setState(() =>
                                    _direction = PaymentDirection.received),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _DirectionCard(
                                label: l.directionSentLabel,
                                subtitle: l.directionSentSubtitle,
                                icon: Icons.call_made_rounded,
                                isSelected: _direction == PaymentDirection.sent,
                                accentColor: AppColors.negativeDeep,
                                iconBg: AppColors.negative,
                                selectedBg: AppColors.negativeSoft,
                                locked: _isCoreFieldsLocked,
                                onTap: () => setState(
                                    () => _direction = PaymentDirection.sent),
                              ),
                            ),
                          ],
                        ),
                        if (_selectedContact != null) ...[
                          const SizedBox(height: 12),
                          _ContactBalanceChip(
                            contactId: _selectedContact!.id,
                            name: _selectedContact!.name,
                          ),
                        ],
                        const SizedBox(height: 16),

                        // ── Amount hero card ──
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: AppColors.divider, width: 1),
                          ),
                          child: Column(
                            children: [
                              Text(
                                l.paymentAmountLabel.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                  color: AppColors.text3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _direction == PaymentDirection.received
                                        ? '+'
                                        : '−',
                                    style: TextStyle(
                                      fontSize: 44,
                                      fontWeight: FontWeight.w800,
                                      color: _direction ==
                                              PaymentDirection.received
                                          ? AppColors.primaryDeep
                                          : AppColors.negativeOn,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _amountController,
                                      enabled: !_isCoreFieldsLocked,
                                      // Launched from a contact's Aldym/Berdim
                                      // button: contact + direction are already
                                      // set, so jump straight to the amount.
                                      autofocus:
                                          widget.preselectedContactId != null &&
                                              widget.initialDirection != null,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 44,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                        color: _direction ==
                                                PaymentDirection.received
                                            ? AppColors.primaryDeep
                                            : AppColors.negativeOn,
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: '0',
                                        hintStyle: TextStyle(
                                          fontSize: 44,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures()
                                          ],
                                          color: (_direction ==
                                                      PaymentDirection.received
                                                  ? AppColors.primaryDeep
                                                  : AppColors.negativeOn)
                                              .withValues(alpha: 0.45),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 10),
                                        isDense: false,
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        DecimalTextInputFormatter(
                                          decimalRange: 4,
                                        ),
                                      ],
                                      onChanged: (_) => setState(() {}),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return l.fieldRequired;
                                        }
                                        final n = double.tryParse(v);
                                        if (n == null || n <= 0) {
                                          return l.amountMustBePositive;
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              if (_showAdvanced) const SizedBox(height: 8),
                              if (_showAdvanced)
                                HspSegmented<String>(
                                  value: _currency,
                                  options: const [
                                    ('TMT', 'TMT'),
                                    ('USD', 'USD'),
                                  ],
                                  onChanged: _isCoreFieldsLocked
                                      ? (_) {}
                                      : (v) => setState(() => _currency = v),
                                ),
                              if (_showAdvanced && _currency == 'USD') ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSoft,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.swap_horiz_rounded,
                                          size: 14, color: AppColors.text2),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${l.rate} · 1 USD =',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.text3,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 80,
                                        child: TextFormField(
                                          controller: _rateController,
                                          enabled: !_isCoreFieldsLocked,
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.text,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            isDense: true,
                                            suffixText: ' TMT',
                                            suffixStyle: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.text3,
                                            ),
                                          ),
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          inputFormatters: [
                                            DecimalTextInputFormatter(
                                              decimalRange: 6,
                                            ),
                                          ],
                                          onChanged: (_) => setState(() {}),
                                          validator: (v) {
                                            if (v == null || v.isEmpty) {
                                              return l.fieldRequired;
                                            }
                                            final n = double.tryParse(v);
                                            if (n == null || n <= 0) {
                                              return l.rateMustBePositive;
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // ── Contact + Date card ──
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: AppColors.divider, width: 1),
                          ),
                          child: Column(
                            children: [
                              // Contact row
                              contactsAsync.when(
                                data: (contacts) {
                                  if (_selectedContact == null &&
                                      widget.preselectedContactId != null) {
                                    final match = contacts
                                        .where((c) =>
                                            c.id == widget.preselectedContactId)
                                        .firstOrNull;
                                    if (match != null) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        if (!mounted ||
                                            _selectedContact != null) {
                                          return;
                                        }
                                        setState(() {
                                          _selectedContact = match;
                                        });
                                      });
                                    }
                                  }
                                  return _FieldRow(
                                    label: l.whoLabel.toUpperCase(),
                                    icon: _selectedContact != null
                                        ? HspAvatar(
                                            name: _selectedContact!.name,
                                            size: HspAvatarSize.sm,
                                            tone: _selectedContact!.id.hashCode,
                                          )
                                        : const Icon(Icons.person_rounded,
                                            size: 16, color: AppColors.text3),
                                    value: _selectedContact?.name ??
                                        l.selectContact,
                                    valueColor: _selectedContact != null
                                        ? AppColors.text
                                        : AppColors.text3,
                                    trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: AppColors.text3),
                                    onTap: _isCoreFieldsLocked
                                        ? null
                                        : () => _showContactPicker(contacts),
                                  );
                                },
                                loading: () => const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: LinearProgressIndicator(
                                      color: AppColors.primary),
                                ),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                              const Divider(
                                  height: 1,
                                  indent: 14,
                                  endIndent: 14,
                                  color: AppColors.divider),
                              // Date row
                              _FieldRow(
                                label: l.entryDate.toUpperCase(),
                                icon: const Icon(Icons.calendar_today_rounded,
                                    size: 16, color: AppColors.text3),
                                value: _dateFmt.format(_paymentDate),
                                onTap: _pickDate,
                              ),
                              const Divider(
                                  height: 1,
                                  indent: 14,
                                  endIndent: 14,
                                  color: AppColors.divider),
                              // Advanced toggle: currency/rate + payment method.
                              _FieldRow(
                                label: l.advancedOptions.toUpperCase(),
                                icon: const Icon(Icons.tune_rounded,
                                    size: 16, color: AppColors.text3),
                                value: '$_currency · ${switch (_method) {
                                  PaymentMethod.cash => l.cash,
                                  PaymentMethod.bank => l.bank,
                                  PaymentMethod.mixed => l.mixed,
                                  PaymentMethod.goods => l.methodGoods,
                                  PaymentMethod.forgiven => l.methodForgiven,
                                }}',
                                trailing: Icon(
                                  _showAdvanced
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 18,
                                  color: AppColors.text3,
                                ),
                                onTap: () => setState(
                                    () => _showAdvanced = !_showAdvanced),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        _KassaEffectCard(
                          title: _kassaEffectTitle(l),
                          hint: _kassaEffectHint(l),
                          neutral: !_method.movesKassa,
                          negative: _method.movesKassa &&
                              _direction == PaymentDirection.sent,
                          expanded: _showAdvanced,
                        ),
                        const SizedBox(height: 16),

                        // ── Payment method (advanced) ──
                        if (_showAdvanced)
                          Text(
                            l.paymentMethod.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: AppColors.text3,
                            ),
                          ),
                        if (_showAdvanced) const SizedBox(height: 8),
                        if (_showAdvanced)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _MethodPill(
                                label: l.cash,
                                icon: Icons.payments_rounded,
                                isSelected: _method == PaymentMethod.cash,
                                onTap: () => setState(
                                    () => _method = PaymentMethod.cash),
                              ),
                              _MethodPill(
                                label: l.bank,
                                icon: Icons.account_balance_rounded,
                                isSelected: _method == PaymentMethod.bank,
                                onTap: () => setState(
                                    () => _method = PaymentMethod.bank),
                              ),
                              // Non-cash settlement methods are created from the
                              // contact screen, not here. Only surface them as a
                              // (selected) pill when editing such a payment, so
                              // the method still renders — same as legacy mixed.
                              if (_method == PaymentMethod.goods)
                                _MethodPill(
                                  label: l.methodGoods,
                                  icon: Icons.inventory_2_rounded,
                                  isSelected: true,
                                  onTap: () {},
                                ),
                              if (_method == PaymentMethod.forgiven)
                                _MethodPill(
                                  label: l.methodForgiven,
                                  icon: Icons.volunteer_activism_rounded,
                                  isSelected: true,
                                  onTap: () {},
                                ),
                            ],
                          ),
                        if (_showAdvanced) const SizedBox(height: 16),

                        // ── Note ──
                        Text(
                          l.note.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: AppColors.text3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: AppColors.divider, width: 1),
                          ),
                          child: TextFormField(
                            controller: _noteController,
                            maxLines: 3,
                            style: AppTextStyles.body,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: l.notePlaceholder,
                              hintStyle:
                                  const TextStyle(color: AppColors.text3),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        RecordAttachmentField(
                          controller: _attachmentController,
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Sticky footer ──
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0F071512),
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _onSaveTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isEditing ? l.save : l.nextAllocate,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (!isEditing) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward_rounded,
                                      size: 16),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(AppLocalizations l, bool isEditing) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
            tooltip: l.back,
            onPressed: _goBack,
          ),
          Text(
            isEditing ? l.editPayment : l.addPayment,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: AppColors.text2),
            tooltip: l.cancel,
            onPressed: _goBack,
          ),
        ],
      ),
    );
  }
}

// ── Direction card ──────────────────────────────────────────────────────────

class _DirectionCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final Color iconBg;
  final Color selectedBg;
  final bool locked;
  final VoidCallback onTap;

  const _DirectionCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.iconBg,
    required this.selectedBg,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: GestureDetector(
        onTap: locked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected ? accentColor : AppColors.divider,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected ? iconBg : AppColors.surfaceSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: isSelected ? Colors.white : AppColors.text2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? accentColor : AppColors.text,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Field row ───────────────────────────────────────────────────────────────

class _FieldRow extends StatelessWidget {
  final String label;
  final Widget icon;
  final String value;
  final Color valueColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _FieldRow({
    required this.label,
    required this.icon,
    required this.value,
    this.valueColor = AppColors.text,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            SizedBox(width: 32, height: 32, child: Center(child: icon)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.overline,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: valueColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

// ── Kassa effect preview ───────────────────────────────────────────────────

class _KassaEffectCard extends StatelessWidget {
  final String title;
  final String hint;
  final bool neutral;
  final bool negative;
  final bool expanded;

  const _KassaEffectCard({
    required this.title,
    required this.hint,
    required this.neutral,
    required this.negative,
    required this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    final bg = neutral
        ? AppColors.surfaceSoft
        : negative
            ? AppColors.negativeSoft
            : AppColors.primarySoft;
    final fg = neutral
        ? AppColors.text2
        : negative
            ? AppColors.negativeDeep
            : AppColors.primaryDeep;
    final icon = neutral
        ? Icons.remove_rounded
        : negative
            ? Icons.north_rounded
            : Icons.south_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                if (expanded) ...[
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Method pill ─────────────────────────────────────────────────────────────

class _MethodPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MethodPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.dark : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: isSelected
              ? null
              : Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.text,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Contact balance chip ────────────────────────────────────────────────────

/// Shows, inside the payment form, what the selected contact currently owes or
/// is owed — so the user sees what they're settling before typing an amount.
/// Reads the same per-contact outstanding totals as the contact detail header,
/// so the figure always reconciles with that screen.
class _ContactBalanceChip extends ConsumerWidget {
  final String contactId;
  final String name;

  const _ContactBalanceChip({required this.contactId, required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final receivable = ref.watch(contactTotalReceivableProvider(contactId));
    final payable = ref.watch(contactTotalPayableProvider(contactId));
    final cur = CurrencyService();

    final IconData icon;
    final Color bg;
    final Color fg;
    final String text;
    if (receivable > 0) {
      icon = Icons.south_rounded;
      bg = AppColors.primarySoft;
      fg = AppColors.primaryDeep;
      text = l.contactOwesYouChip(
          name, cur.formatAmount(receivable, settings.displayCurrency));
    } else if (payable > 0) {
      icon = Icons.north_rounded;
      bg = AppColors.negativeSoft;
      fg = AppColors.negativeDeep;
      text = l.youOweContactChip(
          name, cur.formatAmount(payable, settings.displayCurrency));
    } else {
      icon = Icons.info_outline_rounded;
      bg = AppColors.surfaceSoft;
      fg = AppColors.text2;
      text = l.noOpenDebtChip;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

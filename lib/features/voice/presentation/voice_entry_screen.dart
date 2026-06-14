import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category_presets.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_categories_provider.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
import 'package:toy_depderi/features/payments/presentation/widgets/payment_decision_widgets.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_source_panel.dart';
import 'package:toy_depderi/features/voice/domain/ledger_action_resolver.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';
import 'package:toy_depderi/features/voice/presentation/voice_provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

// ── Lock screen (voice not enabled) ──────────────────────────────────────────

class VoiceLicenseLockedWidget extends StatelessWidget {
  const VoiceLicenseLockedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.text),
                    tooltip: l10n.back,
                    onPressed: () => context.pop(),
                  ),
                  Text(
                    l10n.voiceEntry,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 48,
                        color: AppColors.text3,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.voiceTagline,
                      style: AppTextStyles.title,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.voiceLockedBody,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/license'),
                        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                        label: Text(l10n.unlockLicense),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        l10n.cancel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Main screen ───────────────────────────────────────────────────────────────

class VoiceEntryScreen extends ConsumerStatefulWidget {
  const VoiceEntryScreen({
    super.key,
    this.initialResult,
    this.captureId,
    this.autoConfirm = false,
  });

  final ParsedVoiceEntry? initialResult;
  final String? captureId;
  final bool autoConfirm;

  @override
  ConsumerState<VoiceEntryScreen> createState() => _VoiceEntryScreenState();
}

class _VoiceEntryScreenState extends ConsumerState<VoiceEntryScreen>
    with TickerProviderStateMixin {
  Timer? _elapsedTimer;
  Duration _elapsed = Duration.zero;

  final _formKey = GlobalKey<FormState>();
  String? _selectedContactId;
  String _kind = 'entry'; // 'entry' | 'expense'
  String _entryType = 'receivable';
  String? _flow; // 'in' | 'out' — money direction from the parser.
  // Null → balance-based auto decision; true → force payment; false → new debt.
  bool? _userOverridePayment;
  String? _expenseCategoryId; // resolved preset id when _kind == 'expense'
  final _amountCtrl = TextEditingController();
  String _currency = 'TMT';
  final _rateCtrl = TextEditingController(text: '20');
  final _dateCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late final RecordAttachmentController _attachmentController;
  String? _aiParsedContactName;
  String? _transcript;
  bool _autoConfirmAttempted = false;

  // Pulse animation
  late final AnimationController _pulseCtrl;
  // Spin animation for processing
  late final AnimationController _spinCtrl;

  @override
  void initState() {
    super.initState();
    _attachmentController = RecordAttachmentController(
      ref.read(recordAttachmentServiceProvider),
    );
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    final initialResult = widget.initialResult;
    if (initialResult != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(voiceNotifierProvider.notifier).loadPreview(initialResult);
        }
      });
    }
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _dateCtrl.dispose();
    _noteCtrl.dispose();
    _attachmentController.dispose();
    _pulseCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  void _startElapsedTimer() {
    _elapsed = Duration.zero;
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  void _stopElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
  }

  String get _elapsedLabel {
    final m = _elapsed.inMinutes.toString().padLeft(2, '0');
    final s = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Renders the currently selected entry date (not always "today").
  String _formatSelectedDateLabel(AppLocalizations l10n) {
    final parsed = DateTime.tryParse(_dateCtrl.text);
    if (parsed == null) return _dateCtrl.text;
    final now = DateTime.now();
    final isToday = parsed.year == now.year &&
        parsed.month == now.month &&
        parsed.day == now.day;
    final formatted = DateFormat('dd.MM.yyyy').format(parsed);
    return isToday ? '${l10n.today} · $formatted' : formatted;
  }

  void _prefillFromResult(VoiceStatePreview preview) {
    final r = preview.result;
    setState(() {
      _kind = r.kind;
      _entryType = r.entryType;
      _flow = r.flow;
      _userOverridePayment = null;
      _amountCtrl.text = centsToInputText(r.amount);
      _currency = r.currency;
      _rateCtrl.text =
          r.rate.toStringAsFixed(r.rate == r.rate.truncateToDouble() ? 0 : 2);
      _dateCtrl.text =
          r.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
      // Keep the spoken/recognized text on the record: prefer an explicit
      // parsed note, otherwise fall back to the raw transcript so the original
      // phrasing is preserved on the transaction (and in the shared PDF).
      _noteCtrl.text = (r.note != null && r.note!.trim().isNotEmpty)
          ? r.note!.trim()
          : (r.transcript?.trim() ?? '');
      _aiParsedContactName = r.contactName;
      _transcript = r.transcript;
      _expenseCategoryId =
          r.kind == 'expense' ? expensePresetCategoryId(r.categoryKey) : null;
    });

    unawaited(_prepareParsedResult(r));
  }

  Future<void> _prepareParsedResult(ParsedVoiceEntry result) async {
    if (result.kind == 'expense') {
      await ref.read(expenseCategoriesDaoProvider).ensureDefaultCategories();
      if (mounted && widget.autoConfirm) _scheduleAutoConfirm();
      return;
    }

    final contacts = await ref.read(allContactsWatchProvider.future);
    if (!mounted) return;
    final resolved = ref
        .read(voiceNotifierProvider.notifier)
        .resolveContact(result.contactName, contacts);
    if (resolved == null) return;

    setState(() => _selectedContactId = resolved.id);
    if (widget.autoConfirm) _scheduleAutoConfirm();
  }

  void _scheduleAutoConfirm() {
    if (_autoConfirmAttempted) return;
    _autoConfirmAttempted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_confirm());
    });
  }

  /// Resolves whether the parsed money movement settles an existing balance
  /// (payment) or creates a new debt, given the contact's current balances.
  ({
    bool canSettle,
    bool isPayment,
    EntryType newEntryType,
    PaymentDirection? settleDirection,
  }) _decision(int outstandingReceivable, int outstandingPayable) {
    final resolved = LedgerActionResolver.resolve(
      flow: _flow,
      entryTypeHint: _entryType,
      outstandingReceivable: outstandingReceivable,
      outstandingPayable: outstandingPayable,
    );
    final asNewEntry = LedgerActionResolver.resolve(
      flow: _flow,
      entryTypeHint: _entryType,
      outstandingReceivable: 0,
      outstandingPayable: 0,
    );
    final canSettle = resolved.isPayment;
    final isPayment = canSettle && (_userOverridePayment ?? true);
    return (
      canSettle: canSettle,
      isPayment: isPayment,
      newEntryType: asNewEntry.entryType ?? EntryType.receivable,
      settleDirection: resolved.paymentDirection,
    );
  }

  /// Infers a payment direction when the user explicitly forces "Töleg" via the
  /// type picker. Settles against an existing balance if there is one; otherwise
  /// falls back to the parsed money flow ('in' → received, 'out' → sent).
  PaymentDirection _inferPaymentDirection(
      int outstandingReceivable, int outstandingPayable) {
    if (outstandingReceivable > 0 &&
        outstandingReceivable >= outstandingPayable) {
      return PaymentDirection.received;
    }
    if (outstandingPayable > 0) {
      return PaymentDirection.sent;
    }
    return _flow == 'out' ? PaymentDirection.sent : PaymentDirection.received;
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_kind == 'expense') {
      await _confirmExpense();
      return;
    }
    final contactId = _selectedContactId;
    if (contactId == null) return;

    final outstandingReceivable =
        ref.read(contactTotalReceivableProvider(contactId));
    final outstandingPayable = ref.read(contactTotalPayableProvider(contactId));

    // User forced "Töleg": record a payment, inferring the direction.
    if (_kind == 'payment') {
      await _confirmPayment(contactId,
          _inferPaymentDirection(outstandingReceivable, outstandingPayable));
      return;
    }

    final decision = _decision(outstandingReceivable, outstandingPayable);

    if (decision.isPayment) {
      await _confirmPayment(contactId, decision.settleDirection!);
    } else {
      await _confirmEntry(contactId, decision.newEntryType);
    }
  }

  Future<void> _confirmEntry(String contactId, EntryType entryType) async {
    final l10n = AppLocalizations.of(context)!;

    if (!ref.read(canAddLedgerRecordProvider)) {
      await showUpgradeSheet(
        context,
        ref,
        reason: l10n.upgradeFreeLimitReached,
      );
      return;
    }

    final amount = _amountCents();
    final rate = double.tryParse(_rateCtrl.text) ?? 20;
    final currencyService = CurrencyService();
    final now = DateTime.now();

    final entry = Entry(
      id: const Uuid().v4(),
      contactId: contactId,
      entryType: entryType,
      amount: amount,
      currency: _currency,
      rate: rate,
      amountTmt: currencyService.toTmt(amount, _currency, rate),
      amountUsd: currencyService.toUsd(amount, _currency, rate),
      settlementType: SettlementType.due,
      entryDate: DateFormat('yyyy-MM-dd').parse(_dateCtrl.text),
      status: EntryStatus.open,
      note: _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
      createdAt: now,
      updatedAt: now,
    );

    await ref.read(entriesDaoProvider).upsert(entry);
    await _attachmentController.save('entry', entry.id);
    await _markCaptureDone(entry.id, 'entry');
    if (mounted) context.pop();
  }

  /// Records a payment that settles existing debt, reusing the same allocation
  /// (FIFO + credit balance) path as the manual payment screen. Never blocked
  /// by the free-tier limit.
  Future<void> _confirmPayment(
      String contactId, PaymentDirection direction) async {
    final l10n = AppLocalizations.of(context)!;
    final amount = _amountCents();
    final rate = double.tryParse(_rateCtrl.text) ?? 20;
    final currencyService = CurrencyService();
    final now = DateTime.now();

    final payment = Payment(
      id: const Uuid().v4(),
      contactId: contactId,
      direction: direction,
      amount: amount,
      currency: _currency,
      rate: rate,
      amountTmt: currencyService.toTmt(amount, _currency, rate),
      amountUsd: currencyService.toUsd(amount, _currency, rate),
      method: PaymentMethod.cash,
      paymentDate: DateFormat('yyyy-MM-dd').parse(_dateCtrl.text),
      note: _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
      createdAt: now,
      updatedAt: now,
    );

    final openEntries = await getOutstandingOpenEntries(
      entriesRepository: ref.read(entriesDaoProvider),
      db: ref.read(appDatabaseProvider),
      contactId: contactId,
    );
    final result =
        computeAllocation(payment: payment, openEntries: openEntries);

    final saved = await ref.read(savePaymentProvider.notifier).save(
          payment: payment,
          allocations: result.allocations,
          updatedEntries: result.updatedEntries,
          newCreditBalance: result.newCreditBalance,
        );
    if (!saved) {
      final error = ref.read(savePaymentProvider).error;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.genericError(error.toString()))),
      );
      return;
    }
    await _attachmentController.save('payment', payment.id);
    await _markCaptureDone(payment.id, 'payment');
    if (mounted) context.pop();
  }

  Future<void> _confirmExpense() async {
    final categoryId = _expenseCategoryId;
    if (categoryId == null) return;
    final l10n = AppLocalizations.of(context)!;

    if (!ref.read(canAddExpenseProvider)) {
      await showUpgradeSheet(
        context,
        ref,
        reason: l10n.upgradeFreeLimitReached,
      );
      return;
    }

    final amount = _amountCents();
    final rate = double.tryParse(_rateCtrl.text) ?? 20;
    final currencyService = CurrencyService();
    final now = DateTime.now();

    final expense = Expense(
      id: const Uuid().v4(),
      categoryId: categoryId,
      amount: amount,
      currency: _currency,
      rate: rate,
      amountTmt: currencyService.toTmt(amount, _currency, rate),
      amountUsd: currencyService.toUsd(amount, _currency, rate),
      method: 'cash',
      expenseDate: DateFormat('yyyy-MM-dd').parse(_dateCtrl.text),
      note: _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
      paidFromCash: true,
      createdAt: now,
      updatedAt: now,
    );

    await ref.read(expensesDaoProvider).upsert(expense);
    await _attachmentController.save('expense', expense.id);
    await _markCaptureDone(expense.id, 'expense');
    if (mounted) context.pop();
  }

  Future<void> _markCaptureDone(String recordId, String recordType) async {
    final captureId = widget.captureId;
    if (captureId == null) return;
    await ref.read(quickCaptureDaoProvider).markDone(
          captureId,
          linkedRecordId: recordId,
          linkedRecordType: recordType,
        );
  }

  /// Amount in cents, or `0` when the field is empty or mid-edit. Safe to call
  /// from `build`/getters — never throws on partial input.
  int _amountCents() => tryParseMoneyToCents(_amountCtrl.text) ?? 0;

  bool get _canConfirm {
    if (_amountCents() <= 0) return false;
    return _kind == 'expense'
        ? _expenseCategoryId != null
        : _selectedContactId != null;
  }

  /// Localized label for the currently resolved expense category.
  String _expenseCategoryLabel(AppLocalizations l10n) {
    final id = _expenseCategoryId;
    if (id == null) return l10n.selectCategory;
    final categories = ref.read(allExpenseCategoriesProvider).valueOrNull ??
        <ExpenseCategory>[];
    final category = categories.where((c) => c.id == id).firstOrNull;
    return category != null ? expenseCategoryLabel(category, l10n) : id;
  }

  /// Lets the user correct the transaction type the AI chose (the most common
  /// mistake is algy↔bergi). Offers expense too when expense tracking is on.
  void _showTypePicker(AppLocalizations l10n) {
    final expensesEnabled =
        ref.read(settingsProvider.select((s) => s.expensesEnabled));
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 16),
            Text(
              l10n.typeLabel,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            _TypeOption(
              label: l10n.receivable,
              selected: _kind == 'entry' && _entryType == 'receivable',
              onTap: () => _selectType(kind: 'entry', entryType: 'receivable'),
            ),
            _TypeOption(
              label: l10n.payable,
              selected: _kind == 'entry' && _entryType == 'payable',
              onTap: () => _selectType(kind: 'entry', entryType: 'payable'),
            ),
            _TypeOption(
              label: l10n.optionPayment,
              selected: _kind == 'payment',
              onTap: () => _selectType(kind: 'payment'),
            ),
            if (expensesEnabled)
              _TypeOption(
                label: l10n.expense,
                selected: _kind == 'expense',
                onTap: () => _selectType(kind: 'expense'),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _selectType({required String kind, String entryType = 'receivable'}) {
    Navigator.pop(context);
    setState(() {
      _kind = kind;
      if (kind == 'entry') {
        _entryType = entryType;
        // Manual type pick overrides the parsed flow so the payment decision
        // stays consistent (receivable => out, payable => in).
        _flow = entryType == 'payable' ? 'in' : 'out';
        _userOverridePayment = null;
      } else if (kind == 'payment') {
        // Forced payment: direction is inferred at save time from the
        // contact's balance (falling back to the parsed flow).
        _userOverridePayment = true;
      } else {
        // Switching to expense: seed a default category so the row is valid;
        // the user can still change it via the category picker.
        _expenseCategoryId ??= expensePresetCategoryId('other');
      }
    });
    if (kind == 'expense') {
      ref.read(expenseCategoriesDaoProvider).ensureDefaultCategories();
    }
  }

  void _showCategoryPicker() {
    final categories = ref.read(allExpenseCategoriesProvider).valueOrNull ??
        <ExpenseCategory>[];
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 16),
            Text(
              l10n.selectCategory,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in categories)
                    ListTile(
                      title: Text(
                        expenseCategoryLabel(c, l10n),
                        style: AppTextStyles.bodyStrong,
                      ),
                      trailing: c.id == _expenseCategoryId
                          ? const Icon(Icons.check_rounded,
                              color: AppColors.primary, size: 18)
                          : null,
                      onTap: () {
                        setState(() => _expenseCategoryId = c.id);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entitlement = ref.watch(entitlementProvider);
    if (!entitlement.can(ProFeature.voice)) {
      return const VoiceLicenseLockedWidget();
    }

    final voiceState = ref.watch(voiceNotifierProvider);
    final isParsing = voiceState is VoiceStateParsing;
    final l10n = AppLocalizations.of(context)!;

    ref.listen<VoiceState>(voiceNotifierProvider, (prev, next) {
      if (next is VoiceStateRecording && prev is! VoiceStateRecording) {
        _startElapsedTimer();
      }
      if (prev is VoiceStateRecording && next is! VoiceStateRecording) {
        _stopElapsedTimer();
      }
      if (next is VoiceStatePreview && prev is! VoiceStatePreview) {
        _prefillFromResult(next);
      }
    });

    return PopScope(
      canPop: !isParsing,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              _buildAppBar(voiceState, l10n, isParsing),
              Expanded(child: _buildBody(voiceState, l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(VoiceState state, AppLocalizations l10n, bool isParsing) {
    final isConfirm = state is VoiceStatePreview;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
            tooltip: l10n.back,
            onPressed: isParsing
                ? null
                : () {
                    ref.read(voiceNotifierProvider.notifier).reset();
                    context.pop();
                  },
          ),
          Text(
            isConfirm ? l10n.confirmTitle : l10n.voiceEntry,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const Spacer(),
          if (isConfirm)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: AppColors.text2),
              tooltip: l10n.retry,
              onPressed: () => ref.read(voiceNotifierProvider.notifier).retry(),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(VoiceState state, AppLocalizations l10n) {
    return switch (state) {
      VoiceStateIdle() => _buildIdle(l10n),
      VoiceStateRecording(amplitudes: final amps) =>
        _buildRecording(amps, l10n),
      VoiceStateParsing() => _buildProcessing(l10n),
      VoiceStatePreview() => _buildPreview(l10n),
      VoiceStateError(message: final msg) => _buildError(msg, l10n),
    };
  }

  // ── Idle ──────────────────────────────────────────────────────────────────

  Widget _buildIdle(AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 220,
          height: 220,
          child: Center(
            child: GestureDetector(
              onTap: () =>
                  ref.read(voiceNotifierProvider.notifier).startRecording(),
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.55),
                      blurRadius: 36,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(Icons.mic_rounded,
                    size: 40, color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(height: 36),
        Text(
          l10n.voiceSayEntry,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.voiceExample,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ── Recording ─────────────────────────────────────────────────────────────

  Widget _buildRecording(List<double> amplitudes, AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 220,
          height: 220,
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // 3 expanding pulse rings
                  for (int i = 0; i < 3; i++)
                    _PulseRing(
                      progress: (_pulseCtrl.value + i * 0.33) % 1.0,
                    ),
                  // Main button
                  GestureDetector(
                    onTap: () =>
                        ref.read(voiceNotifierProvider.notifier).stopAndParse(),
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.negative,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.negative.withValues(alpha: 0.6),
                            blurRadius: 36,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 36),
        Text(
          _elapsedLabel,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.voiceTapToStop,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  // ── Processing ────────────────────────────────────────────────────────────

  Widget _buildProcessing(AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Faint outer halo pulse
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (context, _) {
                  final scale = 1.0 + _pulseCtrl.value * 0.3;
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 168,
                      height: 168,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.18),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              // Spinning ring
              AnimatedBuilder(
                animation: _spinCtrl,
                builder: (context, _) {
                  return Transform.rotate(
                    angle: _spinCtrl.value * 2 * math.pi,
                    child: CustomPaint(
                      size: const Size(138, 138),
                      painter: _SpinRingPainter(color: AppColors.primary),
                    ),
                  );
                },
              ),
              // Center orb with bounce dots
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.55),
                      blurRadius: 36,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (context, _) {
                        final phase = (_pulseCtrl.value + i * 0.13) % 1.0;
                        final bounce =
                            math.sin(phase * math.pi * 2) * 0.5 + 0.5;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3.5),
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white
                                .withValues(alpha: 0.5 + bounce * 0.5),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Text(
          l10n.smartAddParsing,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.voiceProcessing,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  // ── Preview / confirm ─────────────────────────────────────────────────────

  Widget _buildPreview(AppLocalizations l10n) {
    final contactsAsync = ref.watch(allContactsWatchProvider);
    final contacts = contactsAsync.valueOrNull ?? <Contact>[];

    final selectedContact = _selectedContactId != null
        ? contacts.where((c) => c.id == _selectedContactId).firstOrNull
        : null;

    // Payment-vs-new-debt decision — only for ledger entries with a contact.
    final decision = (_kind == 'entry' && _selectedContactId != null)
        ? _decision(
            ref.watch(contactTotalReceivableProvider(_selectedContactId!)),
            ref.watch(contactTotalPayableProvider(_selectedContactId!)),
          )
        : null;

    // Inferred direction when the user forced "Töleg" via the type picker.
    final forcedPaymentDirection =
        (_kind == 'payment' && _selectedContactId != null)
            ? _inferPaymentDirection(
                ref.watch(contactTotalReceivableProvider(_selectedContactId!)),
                ref.watch(contactTotalPayableProvider(_selectedContactId!)),
              )
            : null;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (widget.captureId != null) ...[
            CaptureSourcePanel(captureId: widget.captureId!),
            const SizedBox(height: 14),
          ],
          // Transcript card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.infoSoft,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const HspIconBox(
                  icon: Icons.mic_rounded,
                  variant: HspIconBoxVariant.info,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.voiceTranscriptLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.infoOn,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (_transcript != null && _transcript!.trim().isNotEmpty)
                            ? '"${_transcript!.trim()}"'
                            : _kind == 'expense'
                                ? '${l10n.expense} · ${_expenseCategoryLabel(l10n)} · ${_amountCtrl.text} $_currency'
                                : _aiParsedContactName != null
                                    ? '$_aiParsedContactName · ${_amountCtrl.text} $_currency · ${_entryType == 'receivable' ? l10n.receivable : l10n.payable}'
                                    : '${_amountCtrl.text} $_currency',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.infoOn,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Payment vs new-debt decision — shown only when the contact has a
          // balance this money could settle. Defaults to "payment".
          if (decision != null && decision.canSettle) ...[
            PaymentDecisionToggle(
              isPayment: decision.isPayment,
              onChanged: (v) => setState(() => _userOverridePayment = v),
              l10n: l10n,
            ),
            const SizedBox(height: 14),
          ],

          // Result card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.divider, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.result,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text3,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),

                // Type (tap to change)
                _ResultRow(
                  label: l10n.typeLabel,
                  child: GestureDetector(
                    onTap: () => _showTypePicker(l10n),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_kind == 'payment')
                          PaymentKindChip(
                              direction: forcedPaymentDirection ??
                                  PaymentDirection.received,
                              l10n: l10n)
                        else if (decision != null && decision.isPayment)
                          PaymentKindChip(
                              direction: decision.settleDirection!, l10n: l10n)
                        else
                          _TypeChip(
                              kind: _kind, entryType: _entryType, l10n: l10n),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded,
                            size: 16, color: AppColors.text3),
                      ],
                    ),
                  ),
                ),
                const _Hr(),

                // Contact (entry) or Category (expense)
                if (_kind == 'expense')
                  _ResultRow(
                    label: l10n.expenseCategory,
                    child: GestureDetector(
                      onTap: _showCategoryPicker,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _expenseCategoryLabel(l10n),
                            style: AppTextStyles.bodyStrong,
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              size: 16, color: AppColors.text3),
                        ],
                      ),
                    ),
                  )
                else
                  _ResultRow(
                    label: l10n.contact,
                    child: GestureDetector(
                      onTap: () => _showContactPicker(contacts),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selectedContact != null) ...[
                            HspAvatar(
                              name: selectedContact.name,
                              size: HspAvatarSize.sm,
                              tone: selectedContact.id.hashCode,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              selectedContact.name,
                              style: AppTextStyles.bodyStrong,
                            ),
                          ] else
                            Text(
                              _aiParsedContactName ??
                                  l10n.smartAddSelectContact,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              size: 16, color: AppColors.text3),
                        ],
                      ),
                    ),
                  ),
                const _Hr(),

                // Amount (editable)
                _ResultRow(
                  label: l10n.amount,
                  child: SizedBox(
                    width: 160,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: TextField(
                            controller: _amountCtrl,
                            textAlign: TextAlign.right,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                              color: AppColors.text,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => setState(() =>
                              _currency = _currency == 'TMT' ? 'USD' : 'TMT'),
                          child: Text(
                            _currency,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const _Hr(),

                // Date
                _ResultRow(
                  label: l10n.entryDate,
                  child: GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateFormat('yyyy-MM-dd').parse(_dateCtrl.text),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() => _dateCtrl.text =
                            DateFormat('yyyy-MM-dd').format(picked));
                      }
                    },
                    child: Text(
                      _formatSelectedDateLabel(l10n),
                      style: AppTextStyles.bodyStrong,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.note,
              hintText: l10n.notePlaceholder,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          RecordAttachmentField(
            controller: _attachmentController,
          ),
          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        ref.read(voiceNotifierProvider.notifier).retry(),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(l10n.retry),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.text2,
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _canConfirm ? _confirm : null,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text(l10n.smartAddSave),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.surfaceSoft,
                      disabledForegroundColor: AppColors.text3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showContactPicker(List<Contact> contacts) async {
    final nameController =
        TextEditingController(text: _aiParsedContactName?.trim() ?? '');
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final l = AppLocalizations.of(context)!;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 16),
                  Text(
                    l.selectContact,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final contact in contacts.take(10))
                          ListTile(
                            leading: HspAvatar(
                              name: contact.name,
                              size: HspAvatarSize.sm,
                              tone: contact.id.hashCode,
                            ),
                            title: Text(contact.name),
                            onTap: () =>
                                Navigator.pop(sheetContext, contact.id),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: l.fieldLabelFullName,
                            ),
                            onChanged: (_) => setSheetState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: l.addContact,
                          onPressed: nameController.text.trim().isEmpty
                              ? null
                              : () async {
                                  final now = DateTime.now();
                                  final contact = Contact(
                                    id: const Uuid().v4(),
                                    name: nameController.text.trim(),
                                    type: ContactType.both,
                                    createdAt: now,
                                    updatedAt: now,
                                  );
                                  await ref
                                      .read(contactsDaoProvider)
                                      .upsert(contact);
                                  if (sheetContext.mounted) {
                                    Navigator.pop(sheetContext, contact.id);
                                  }
                                },
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    nameController.dispose();
    if (selectedId != null && mounted) {
      setState(() => _selectedContactId = selectedId);
    }
  }

  // ── Error ─────────────────────────────────────────────────────────────────

  Widget _buildError(String message, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const HspIconBox(
            icon: Icons.error_outline_rounded,
            variant: HspIconBoxVariant.negative,
            size: 64,
          ),
          const SizedBox(height: 20),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => ref.read(voiceNotifierProvider.notifier).retry(),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(l10n.tryAgain),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.text2,
                side: const BorderSide(color: AppColors.divider),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Pulse ring ───────────────────────────────────────────────────────────────

class _PulseRing extends StatelessWidget {
  final double progress;
  const _PulseRing({required this.progress});

  @override
  Widget build(BuildContext context) {
    final scale = 1.0 + progress * 0.8;
    final opacity = (1.0 - progress).clamp(0.0, 0.18);
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withValues(alpha: opacity),
        ),
      ),
    );
  }
}

// ── Spinning arc painter ─────────────────────────────────────────────────────

class _SpinRingPainter extends CustomPainter {
  final Color color;
  _SpinRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          Colors.transparent,
          color.withValues(alpha: 0.3),
          color,
        ],
        stops: const [0.0, 0.55, 0.85, 1.0],
      ).createShader(rect);
    canvas.drawArc(rect.deflate(2), 0, 2 * math.pi, false, paint);
  }

  @override
  bool shouldRepaint(covariant _SpinRingPainter old) => old.color != color;
}

// ── Type chip ────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final String kind; // 'entry' | 'expense'
  final String entryType; // 'receivable' | 'payable'
  final AppLocalizations l10n;
  const _TypeChip({
    required this.kind,
    required this.entryType,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final isReceivable = kind == 'entry' && entryType == 'receivable';
    final label = kind == 'expense'
        ? l10n.expense
        : (isReceivable ? l10n.receivable : l10n.payable);
    final color = isReceivable ? AppColors.primary : AppColors.negative;
    final bg = isReceivable ? AppColors.primarySoft : AppColors.negativeSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ── Type option (type picker row) ────────────────────────────────────────────

class _TypeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TypeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: selected ? AppColors.primary : AppColors.text,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.primary, size: 18)
          : null,
      onTap: onTap,
    );
  }
}

// ── Result row ───────────────────────────────────────────────────────────────

class _ResultRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _ResultRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.caption,
          ),
          child,
        ],
      ),
    );
  }
}

class _Hr extends StatelessWidget {
  const _Hr();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.divider);
  }
}

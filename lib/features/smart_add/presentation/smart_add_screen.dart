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
import 'package:toy_depderi/features/contacts/domain/contact_matcher.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
import 'package:toy_depderi/features/payments/presentation/widgets/payment_decision_widgets.dart';
import 'package:toy_depderi/features/voice/domain/ledger_action_resolver.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category_presets.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_categories_provider.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/features/smart_add/presentation/smart_add_provider.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class SmartAddScreen extends ConsumerStatefulWidget {
  const SmartAddScreen({super.key});

  @override
  ConsumerState<SmartAddScreen> createState() => _SmartAddScreenState();
}

class _SmartAddScreenState extends ConsumerState<SmartAddScreen> {
  final _textCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _selectedContactId;
  String? _aiParsedContactName;

  // Form fields pre-filled from parse result
  String _kind = 'entry'; // 'entry' | 'expense'
  String _entryType = 'receivable';
  String? _flow; // 'in' | 'out' — money direction from the parser.
  // Null → use the balance-based auto decision; true → force payment;
  // false → force a new debt entry. Reset on each new parse.
  bool? _userOverridePayment;
  String? _expenseCategoryId; // resolved preset id when _kind == 'expense'
  final _amountCtrl = TextEditingController();
  String _currency = 'TMT';
  final _rateCtrl = TextEditingController(text: '20');
  final _dateCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late final RecordAttachmentController _attachmentController;

  @override
  void initState() {
    super.initState();
    _attachmentController = RecordAttachmentController(
      ref.read(recordAttachmentServiceProvider),
    );
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _dateCtrl.dispose();
    _noteCtrl.dispose();
    _attachmentController.dispose();
    Future.microtask(() {
      if (mounted) return;
      ref.read(smartAddNotifierProvider.notifier).reset();
    });
    super.dispose();
  }

  void _prefillFromResult(SmartAddStatePreview preview) {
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
      // Preserve the original phrasing on the record: prefer a parsed note,
      // else the transcript, else the raw text the user typed.
      _noteCtrl.text = (r.note != null && r.note!.trim().isNotEmpty)
          ? r.note!.trim()
          : (r.transcript != null && r.transcript!.trim().isNotEmpty)
              ? r.transcript!.trim()
              : _textCtrl.text.trim();
      _aiParsedContactName = r.contactName;
      // Normalise the AI's category guess onto a real seeded preset id.
      _expenseCategoryId =
          r.kind == 'expense' ? expensePresetCategoryId(r.categoryKey) : null;
    });

    if (r.kind == 'expense') {
      // Make sure the preset categories exist so the resolved id is valid.
      ref.read(expenseCategoriesDaoProvider).ensureDefaultCategories();
      return;
    }

    final contacts =
        ref.read(allContactsWatchProvider).valueOrNull ?? <Contact>[];
    final resolved = resolveContactByName(r.contactName, contacts);
    if (resolved != null) {
      setState(() => _selectedContactId = resolved.id);
    }
  }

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

  /// Resolves whether the parsed money movement is a payment that settles an
  /// existing balance or a new debt, given the contact's current balances.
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
    // The same money flow with no balance tells us what a NEW entry would be.
    final asNewEntry = LedgerActionResolver.resolve(
      flow: _flow,
      entryTypeHint: _entryType,
      outstandingReceivable: 0,
      outstandingPayable: 0,
    );
    final canSettle = resolved.isPayment;
    // Default to payment when a balance can be settled; the user can override.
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

  /// Lets the user correct the AI's classification. Mirrors the voice screen:
  /// algy / bergi / töleg, plus expense when the module is enabled.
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
        _flow = entryType == 'payable' ? 'in' : 'out';
        _userOverridePayment = null;
      } else if (kind == 'payment') {
        _userOverridePayment = true;
      } else {
        _expenseCategoryId ??= expensePresetCategoryId('other');
      }
    });
    if (kind == 'expense') {
      ref.read(expenseCategoriesDaoProvider).ensureDefaultCategories();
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

    final amount = tryParseMoneyToCents(_amountCtrl.text) ?? 0;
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

    // DB write happens ONLY on confirm.
    await ref.read(entriesDaoProvider).upsert(entry);
    await _attachmentController.save('entry', entry.id);
    if (mounted) context.pop();
  }

  /// Records a payment that settles existing debt. Reuses the same allocation
  /// (FIFO + credit balance) path as the manual payment screen. Recording a
  /// payment is never blocked by the free-tier limit.
  Future<void> _confirmPayment(
      String contactId, PaymentDirection direction) async {
    final l10n = AppLocalizations.of(context)!;
    final amount = tryParseMoneyToCents(_amountCtrl.text) ?? 0;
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

    final amount = tryParseMoneyToCents(_amountCtrl.text) ?? 0;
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

    // DB write happens ONLY on confirm.
    await ref.read(expensesDaoProvider).upsert(expense);
    await _attachmentController.save('expense', expense.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final entitlement = ref.watch(entitlementProvider);
    if (!entitlement.can(ProFeature.smartAdd)) {
      return const _SmartAddLockedWidget();
    }

    final smartAddState = ref.watch(smartAddNotifierProvider);
    final isParsing = smartAddState is SmartAddStateParsing;
    final l10n = AppLocalizations.of(context)!;

    ref.listen<SmartAddState>(smartAddNotifierProvider, (prev, next) {
      if (next is SmartAddStatePreview && prev is! SmartAddStatePreview) {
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
              _buildAppBar(smartAddState, l10n, isParsing),
              Expanded(child: _buildBody(smartAddState, l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(
      SmartAddState state, AppLocalizations l10n, bool isParsing) {
    final isConfirm = state is SmartAddStatePreview;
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
                    ref.read(smartAddNotifierProvider.notifier).reset();
                    context.pop();
                  },
          ),
          Text(
            isConfirm ? l10n.confirmTitle : l10n.smartAddTitle,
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
              onPressed: () =>
                  ref.read(smartAddNotifierProvider.notifier).retry(),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(SmartAddState state, AppLocalizations l10n) {
    return switch (state) {
      SmartAddStateIdle() => _buildIdle(l10n),
      SmartAddStateParsing() => _buildProcessing(l10n),
      SmartAddStatePreview() => _buildPreview(l10n),
      SmartAddStateError(message: final msg) => _buildError(msg, l10n),
    };
  }

  // ── Idle: text input ───────────────────────────────────────────────────

  Widget _buildIdle(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 120,
                  height: 120,
                  child: Center(
                    child: HspIconBox(
                      icon: Icons.edit_rounded,
                      variant: HspIconBoxVariant.primary,
                      size: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.smartAddTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.smartAddHint,
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          // Text input section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.smartAddExample,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text3,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _textCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: l10n.smartAddHint,
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.text3,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceSoft,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => ref
                      .read(smartAddNotifierProvider.notifier)
                      .submitText(_textCtrl.text),
                  icon: const Icon(Icons.search_rounded, size: 16),
                  label: Text(l10n.smartAddParse),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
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
        ],
      ),
    );
  }

  // ── Processing ────────────────────────────────────────────────────────

  Widget _buildProcessing(AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 220,
          height: 220,
          child: Center(
            child: SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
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
          l10n.smartAddProcessing,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  // ── Preview / confirm ─────────────────────────────────────────────────

  Widget _buildPreview(AppLocalizations l10n) {
    final contactsAsync = ref.watch(allContactsWatchProvider);
    final contacts = contactsAsync.valueOrNull ?? <Contact>[];
    final currencyService = CurrencyService();

    final parsedAmount = tryParseMoneyToCents(_amountCtrl.text) ?? 0;
    final formattedAmount =
        currencyService.formatAmount(parsedAmount, _currency);

    final selectedContact = _selectedContactId != null
        ? contacts.where((c) => c.id == _selectedContactId).firstOrNull
        : null;

    // Payment-vs-new-debt decision — only for ledger entries with a contact.
    final showDecision = _kind == 'entry' && _selectedContactId != null;
    final decision = showDecision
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

    final Widget typeChip;
    if (_kind == 'expense') {
      typeChip = _TypeChip(kind: 'expense', entryType: _entryType, l10n: l10n);
    } else if (_kind == 'payment') {
      typeChip = PaymentKindChip(
          direction: forcedPaymentDirection ?? PaymentDirection.received,
          l10n: l10n);
    } else if (decision != null && decision.isPayment) {
      typeChip =
          PaymentKindChip(direction: decision.settleDirection!, l10n: l10n);
    } else {
      final et = decision != null
          ? (decision.newEntryType == EntryType.receivable
              ? 'receivable'
              : 'payable')
          : _entryType;
      typeChip = _TypeChip(kind: 'entry', entryType: et, l10n: l10n);
    }
    // Tappable so the user can correct the AI's classification.
    final typeChild = GestureDetector(
      onTap: () => _showTypePicker(l10n),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          typeChip,
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded,
              size: 16, color: AppColors.text3),
        ],
      ),
    );

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Parsed text card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.infoSoft,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const HspIconBox(
                  icon: Icons.edit_rounded,
                  variant: HspIconBoxVariant.info,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '"${_textCtrl.text}"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.infoOn,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

                // Type
                _ResultRow(
                  label: l10n.typeLabel,
                  child: typeChild,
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

                // Amount
                _ResultRow(
                  label: l10n.amount,
                  child: Text(
                    formattedAmount,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: AppColors.text,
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
                        ref.read(smartAddNotifierProvider.notifier).retry(),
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

  bool get _canConfirm => _kind == 'expense'
      ? _expenseCategoryId != null
      : _selectedContactId != null;

  /// Localized label for the currently resolved expense category.
  String _expenseCategoryLabel(AppLocalizations l10n) {
    final id = _expenseCategoryId;
    if (id == null) return l10n.selectCategory;
    final categories = ref.read(allExpenseCategoriesProvider).valueOrNull ??
        <ExpenseCategory>[];
    final category = categories.where((c) => c.id == id).firstOrNull;
    return category != null ? expenseCategoryLabel(category, l10n) : id;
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

  void _showContactPicker(List<Contact> contacts) {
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
              AppLocalizations.of(context)!.selectContact,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            ...contacts.take(10).map((c) => ListTile(
                  leading: HspAvatar(
                    name: c.name,
                    size: HspAvatarSize.sm,
                    tone: c.id.hashCode,
                  ),
                  title: Text(
                    c.name,
                    style: AppTextStyles.bodyStrong,
                  ),
                  onTap: () {
                    setState(() => _selectedContactId = c.id);
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────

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
              onPressed: () =>
                  ref.read(smartAddNotifierProvider.notifier).retry(),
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

class _SmartAddLockedWidget extends ConsumerWidget {
  const _SmartAddLockedWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HspIconBox(
                  icon: Icons.edit_note_rounded,
                  variant: HspIconBoxVariant.primary,
                  size: 56,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.smartAddTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.upgradeSmartAdd,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text2,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    showUpgradeSheet(
                      context,
                      ref,
                      reason: l10n.upgradeSmartAdd,
                    );
                  },
                  child: Text(l10n.upgradeHaveCode),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Type chip ────────────────────────────────────────────────────────────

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

// ── Result row ───────────────────────────────────────────────────────────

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

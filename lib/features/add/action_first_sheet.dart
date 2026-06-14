import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/add/action_first_logic.dart';
import 'package:toy_depderi/features/add/widgets/action_first_widgets.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/presentation/add_edit_contact_screen.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_provider.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_categories_provider.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';
import 'package:toy_depderi/features/payments/presentation/payment_save_flow.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

// Re-exported so existing importers of this file keep seeing LedgerActionKind.
export 'package:toy_depderi/features/add/action_first_logic.dart'
    show IntentKind, LedgerActionKind;

enum _AddAudience { contact, noContact }

enum ContactActionShortcut {
  moneyIn,
  moneyOut,
}

class ActionFirstOperation {
  final LedgerActionKind action;
  final IntentKind intent;

  const ActionFirstOperation({
    required this.action,
    required this.intent,
  });
}

Future<void> showActionFirstSheet(
  BuildContext context,
  WidgetRef ref, {
  Contact? contact,
  ActionFirstOperation? initialOperation,
  ContactActionShortcut? contactShortcut,
  VoidCallback? onVoiceNote,
  VoidCallback? onTextNote,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _ActionFirstSheet(
      prefilledContact: contact,
      initialOperation: initialOperation,
      contactShortcut: contactShortcut,
      onVoiceNote: onVoiceNote,
      onTextNote: onTextNote,
    ),
  );
}

class _ActionFirstSheet extends ConsumerStatefulWidget {
  final Contact? prefilledContact;
  final ActionFirstOperation? initialOperation;
  final ContactActionShortcut? contactShortcut;
  final VoidCallback? onVoiceNote;
  final VoidCallback? onTextNote;

  const _ActionFirstSheet({
    this.prefilledContact,
    this.initialOperation,
    this.contactShortcut,
    this.onVoiceNote,
    this.onTextNote,
  });

  @override
  ConsumerState<_ActionFirstSheet> createState() => _ActionFirstSheetState();
}

class _ActionFirstSheetState extends ConsumerState<_ActionFirstSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _searchController = TextEditingController();
  late final RecordAttachmentController _attachmentController;
  LedgerActionKind? _action;
  Contact? _contact;
  _AddAudience? _audience;
  IntentKind? _intent;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  ExpenseCategory? _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _attachmentController = RecordAttachmentController(
      ref.read(recordAttachmentServiceProvider),
    );
    _contact = widget.prefilledContact;
    _action = widget.initialOperation?.action;
    _intent = widget.initialOperation?.intent;
    if (_contact != null) {
      _audience = _AddAudience.contact;
    }
    switch (widget.contactShortcut) {
      case ContactActionShortcut.moneyIn:
      case ContactActionShortcut.moneyOut:
        _action = null;
      case null:
        break;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _searchController.dispose();
    _attachmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final action = _action;
    final needsContact = _audience == _AddAudience.contact && _contact == null;
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _audience == null
                      ? l.addSheetTitle
                      : needsContact
                          ? l.actionWhoTitle
                          : action == null
                              ? l.actionIntentTitle
                              : l.amount,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                // Context breadcrumb (who · what) so the amount/operation steps
                // never lose track of the contact and operation being recorded.
                if (_breadcrumb(l) case final crumb?) ...[
                  const SizedBox(height: 4),
                  Text(
                    crumb,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text3,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (_audience == null)
                  _buildAudienceStep(l)
                else if (needsContact)
                  _buildPersonStep(l)
                else if (action == null)
                  _buildOperationStep(l)
                else
                  _buildAmountStep(l, action),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAudienceStep(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActionTileGrid(children: [
          ActionTile(
            icon: Icons.person_outline_rounded,
            label: l.actionContactPresent,
            subtitle: l.actionContactPresentSubtitle,
            color: AppColors.primary,
            onTap: () => setState(() {
              _audience = _AddAudience.contact;
            }),
          ),
          ActionTile(
            icon: Icons.person_off_outlined,
            label: l.actionContactAbsent,
            subtitle: l.actionContactAbsentSubtitle,
            color: AppColors.text2,
            onTap: () => setState(() {
              _audience = _AddAudience.noContact;
              _contact = null;
            }),
          ),
        ]),
        const SizedBox(height: 16),
        Text(
          l.quickNoteSection.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.text3,
          ),
        ),
        const SizedBox(height: 8),
        ActionNoteRow(
          icon: Icons.mic_rounded,
          label: l.voiceNoteTile,
          onTap: widget.onVoiceNote,
        ),
        const SizedBox(height: 6),
        ActionNoteRow(
          icon: Icons.edit_note_rounded,
          label: l.textNoteTile,
          onTap: widget.onTextNote,
        ),
      ],
    );
  }

  Widget _buildPersonStep(AppLocalizations l) {
    final contacts =
        ref.watch(allContactsWatchProvider).valueOrNull ?? const <Contact>[];
    final favorites = ref.watch(favoriteContactsProvider);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? contacts
        : contacts
            .where((c) => c.name.toLowerCase().contains(query))
            .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (favorites.isNotEmpty) ...[
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, index) => ActionContactAvatar(
                contact: favorites[index],
                onTap: () => _selectContact(favorites[index]),
              ),
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemCount: favorites.length,
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: l.search,
            filled: true,
            fillColor: AppColors.surfaceSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          // Keep the sheet open and push the contact form over it as a plain
          // route on the same navigator (a go_router page push would drop the
          // pageless bottom sheet). On save it pops back with the new contact
          // and we resume at the operation step, instead of dropping the user
          // back on the dashboard.
          onPressed: () async {
            final created = await Navigator.of(context).push<Contact>(
              MaterialPageRoute(
                builder: (_) => const AddEditContactScreen(returnOnSave: true),
              ),
            );
            if (!mounted) return;
            if (created != null) {
              _selectContact(created);
            }
          },
          icon: const Icon(Icons.person_add_alt_rounded),
          label: Text(l.addContact),
        ),
        const SizedBox(height: 10),
        for (final c in filtered.take(8))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: HspAvatar(
              name: c.name,
              size: HspAvatarSize.sm,
              tone: c.id.hashCode,
            ),
            title: Text(c.name),
            onTap: () => _selectContact(c),
          ),
      ],
    );
  }

  Widget _buildOperationStep(AppLocalizations l) {
    final contact = _contact ?? widget.prefilledContact;
    final receivable = contact == null
        ? 0
        : ref.watch(contactTotalReceivableProvider(contact.id));
    final payable = contact == null
        ? 0
        : ref.watch(contactTotalPayableProvider(contact.id));

    final shortcut = widget.contactShortcut;
    final operations = shortcut == ContactActionShortcut.moneyIn
        ? <OperationChoice>[
            OperationChoice(
              action: LedgerActionKind.goodsOut,
              intent: IntentKind.paidNow,
              icon: Icons.storefront_outlined,
              label: l.operationCashGoodsSale,
              color: AppColors.primary,
            ),
            if (receivable > 0)
              OperationChoice(
                action: LedgerActionKind.moneyIn,
                intent: IntentKind.debtPayment,
                icon: Icons.arrow_downward_rounded,
                label: l.operationReceivablePayment,
                color: AppColors.primaryDeep,
              ),
          ]
        : shortcut == ContactActionShortcut.moneyOut
            ? <OperationChoice>[
                OperationChoice(
                  action: LedgerActionKind.goodsIn,
                  intent: IntentKind.paidNow,
                  icon: Icons.shopping_bag_outlined,
                  label: l.operationCashGoodsPurchase,
                  color: AppColors.negative,
                ),
                if (payable > 0)
                  OperationChoice(
                    action: LedgerActionKind.moneyOut,
                    intent: IntentKind.debtPayment,
                    icon: Icons.arrow_upward_rounded,
                    label: l.operationPayablePayment,
                    color: AppColors.negativeDeep,
                  ),
              ]
            : _audience == _AddAudience.contact
                ? <OperationChoice>[
                    OperationChoice(
                      action: LedgerActionKind.goodsOut,
                      intent: IntentKind.newDebt,
                      icon: Icons.inventory_2_outlined,
                      label: l.operationCreditSale,
                      color: AppColors.primaryDeep,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.goodsIn,
                      intent: IntentKind.newDebt,
                      icon: Icons.shopping_bag_outlined,
                      label: l.operationCreditPurchase,
                      color: AppColors.negativeDeep,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.goodsOut,
                      intent: IntentKind.paidNow,
                      icon: Icons.storefront_outlined,
                      label: l.operationCashGoodsSale,
                      color: AppColors.primary,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.goodsIn,
                      intent: IntentKind.paidNow,
                      icon: Icons.shopping_cart_outlined,
                      label: l.operationCashGoodsPurchase,
                      color: AppColors.negative,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.moneyOut,
                      intent: IntentKind.newDebt,
                      icon: Icons.payments_outlined,
                      label: l.operationLoanGiven,
                      color: AppColors.primaryDeep,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.moneyIn,
                      intent: IntentKind.newDebt,
                      icon: Icons.account_balance_wallet_outlined,
                      label: l.operationLoanReceived,
                      color: AppColors.negativeDeep,
                    ),
                  ]
                : <OperationChoice>[
                    OperationChoice(
                      action: LedgerActionKind.goodsOut,
                      intent: IntentKind.paidNow,
                      icon: Icons.storefront_outlined,
                      label: l.operationCashGoodsSale,
                      color: AppColors.primary,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.goodsIn,
                      intent: IntentKind.paidNow,
                      icon: Icons.shopping_bag_outlined,
                      label: l.operationCashGoodsPurchase,
                      color: AppColors.negative,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.moneyOut,
                      intent: IntentKind.expense,
                      icon: Icons.receipt_long_outlined,
                      label: l.intentExpense,
                      color: AppColors.negative,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.moneyIn,
                      intent: IntentKind.cashDeposit,
                      icon: Icons.add_circle_outline_rounded,
                      label: l.operationCashDeposit,
                      color: AppColors.primaryDeep,
                    ),
                    OperationChoice(
                      action: LedgerActionKind.moneyOut,
                      intent: IntentKind.cashAdjustmentOut,
                      icon: Icons.remove_circle_outline_rounded,
                      label: l.operationCashWithdrawal,
                      color: AppColors.negativeDeep,
                    ),
                  ];

    // When only one operation is possible (e.g. a money-in shortcut on a
    // contact with no open receivable), skip the single-tile menu and go
    // straight to the amount step.
    if (operations.length == 1) {
      final only = operations.single;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _action == null) _selectOperation(only);
      });
      return const SizedBox.shrink();
    }

    final repaymentOperations =
        _audience == _AddAudience.contact && shortcut == null
            ? <OperationChoice>[
                if (receivable > 0)
                  OperationChoice(
                    action: LedgerActionKind.moneyIn,
                    intent: IntentKind.debtPayment,
                    icon: Icons.arrow_downward_rounded,
                    label: l.operationReceivablePayment,
                    color: AppColors.primary,
                  ),
                if (payable > 0)
                  OperationChoice(
                    action: LedgerActionKind.moneyOut,
                    intent: IntentKind.debtPayment,
                    icon: Icons.arrow_upward_rounded,
                    label: l.operationPayablePayment,
                    color: AppColors.negative,
                  ),
              ]
            : const <OperationChoice>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActionTileGrid(
          children: [
            for (final operation in operations)
              ActionTile(
                icon: operation.icon,
                label: operation.label,
                color: operation.color,
                onTap: () => _selectOperation(operation),
              ),
          ],
        ),
        if (repaymentOperations.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            l.repaymentActions.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 8),
          ActionTileGrid(
            children: [
              for (final operation in repaymentOperations)
                ActionTile(
                  icon: operation.icon,
                  label: operation.label,
                  color: operation.color,
                  onTap: () => _selectOperation(operation),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildAmountStep(AppLocalizations l, LedgerActionKind action) {
    final categories = ref.watch(allExpenseCategoriesProvider).valueOrNull ??
        const <ExpenseCategory>[];
    if (_intent == IntentKind.expense &&
        _category == null &&
        categories.isNotEmpty) {
      _category = categories.firstWhere(
        (c) => c.presetKey == 'other',
        orElse: () => categories.first,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('action-first-amount'),
          controller: _amountController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [DecimalTextInputFormatter()],
          decoration: InputDecoration(
            labelText: l.amount,
            filled: true,
            fillColor: AppColors.surfaceSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_intent == IntentKind.debtPayment &&
            (action == LedgerActionKind.moneyIn ||
                action == LedgerActionKind.moneyOut)) ...[
          const SizedBox(height: 4),
          HspSegmented<PaymentMethod>(
            value: _paymentMethod,
            options: [
              (PaymentMethod.cash, l.cash),
              (PaymentMethod.bank, l.bank),
            ],
            onChanged: (m) => setState(() => _paymentMethod = m),
          ),
        ],
        if (_intent == IntentKind.expense && categories.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in categories)
                ChoiceChip(
                  label: Text(expenseCategoryLabel(category, l)),
                  selected: _category?.id == category.id,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        TextFormField(
          controller: _noteController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l.note,
            hintText: l.notePlaceholder,
            filled: true,
            fillColor: AppColors.surfaceSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        RecordAttachmentField(
          controller: _attachmentController,
          compact: true,
        ),
        const SizedBox(height: 12),
        ActionPreviewBox(text: _previewText(l, action)),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _saving ? null : () => _save(l, action),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.save),
        ),
      ],
    );
  }

  void _selectContact(Contact contact) {
    setState(() {
      _contact = contact;
    });
  }

  void _selectOperation(OperationChoice operation) {
    setState(() {
      _action = operation.action;
      _intent = operation.intent;
      _paymentMethod = PaymentMethod.cash;
    });
  }

  /// "Who · what" line shown under the sheet title from the operation step
  /// onward, so the contact and chosen operation stay visible while entering the
  /// amount. Returns null before there's anything to show.
  String? _breadcrumb(AppLocalizations l) {
    final contact = _contact ?? widget.prefilledContact;
    final parts = <String>[
      if (contact != null) contact.name,
      if (_operationLabel(l) case final op?) op,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Localized short label for the currently selected (action, intent) pair —
  /// the same labels offered on the operation step.
  String? _operationLabel(AppLocalizations l) {
    final action = _action;
    if (action == null) return null;
    return switch ((action, _intent)) {
      (LedgerActionKind.goodsOut, IntentKind.paidNow) =>
        l.operationCashGoodsSale,
      (LedgerActionKind.goodsIn, IntentKind.paidNow) =>
        l.operationCashGoodsPurchase,
      (LedgerActionKind.goodsOut, IntentKind.newDebt) => l.operationCreditSale,
      (LedgerActionKind.goodsIn, IntentKind.newDebt) =>
        l.operationCreditPurchase,
      (LedgerActionKind.moneyOut, IntentKind.newDebt) => l.operationLoanGiven,
      (LedgerActionKind.moneyIn, IntentKind.newDebt) => l.operationLoanReceived,
      (LedgerActionKind.moneyIn, IntentKind.debtPayment) =>
        l.operationReceivablePayment,
      (LedgerActionKind.moneyOut, IntentKind.debtPayment) =>
        l.operationPayablePayment,
      (LedgerActionKind.moneyOut, IntentKind.expense) => l.intentExpense,
      (LedgerActionKind.moneyIn, IntentKind.cashDeposit) =>
        l.operationCashDeposit,
      (LedgerActionKind.moneyOut, IntentKind.cashAdjustmentOut) =>
        l.operationCashWithdrawal,
      _ => null,
    };
  }

  String _previewText(AppLocalizations l, LedgerActionKind action) {
    final entered = _amountCents();
    final settings = ref.watch(settingsProvider);
    final service = CurrencyService();
    final rate = settings.defaultRate;
    // Balances are stored in the display currency; the kassa box is in TMT.
    // The amount is entered in defaultCurrency, so convert to each before use.
    final amountDisplay = settings.displayCurrency == 'USD'
        ? service.toUsd(entered, settings.defaultCurrency, rate)
        : service.toTmt(entered, settings.defaultCurrency, rate);
    final amountTmt = service.toTmt(entered, settings.defaultCurrency, rate);

    final kassa = ActionFirstLogic.kassaDelta(
      action: action,
      intent: _intent,
      amount: amountTmt,
      paymentMethod: _paymentMethod,
    );
    final kassaEffect = _kassaEffectLabel(l, action, _intent);
    final kassaLine = kassa == null
        ? kassaEffect
        : '$kassaEffect: ${kassa >= 0 ? '+' : '−'}${service.formatAmount(kassa.abs(), 'TMT')}';

    final contact = _contact ?? widget.prefilledContact;
    if (contact == null) return kassaLine;
    final int before = ref.watch(contactTotalReceivableProvider(contact.id)) -
        ref.watch(contactTotalPayableProvider(contact.id));
    final int after = before +
        ActionFirstLogic.netDelta(
          action: action,
          intent: _intent,
          amount: amountDisplay,
        );
    final debtEffect = _debtEffectLabel(l, before, after);
    final netLine =
        '$debtEffect: ${_netLine(l, before, after, settings.displayCurrency)}';
    return '$netLine\n$kassaLine';
  }

  String _debtEffectLabel(AppLocalizations l, int before, int after) {
    final beforeDebt = before.abs();
    final afterDebt = after.abs();
    if (afterDebt > beforeDebt) return l.intentNewDebt;
    if (afterDebt < beforeDebt) return l.intentDebtPayment;
    return l.intentPaidNow;
  }

  String _kassaEffectLabel(
    AppLocalizations l,
    LedgerActionKind action,
    IntentKind? intent,
  ) {
    final delta = ActionFirstLogic.kassaDelta(
      action: action,
      intent: intent,
      amount: 1,
      paymentMethod: _paymentMethod,
    );
    if (delta == null || delta == 0) return l.kassaMoneyUnchanged;
    return delta > 0 ? l.kassaMoneyIncreases : l.kassaMoneyDecreases;
  }

  /// Directional before→after line, e.g. "Ol maňa 300 TMT → 100 TMT bermeli".
  /// When both sides point the same way, the direction phrase is said once;
  /// otherwise each side is phrased independently. No +/− signs — the words
  /// carry who owes whom.
  String _netLine(AppLocalizations l, int before, int after, String currency) {
    final service = CurrencyService();
    String fmt(int v) => service.formatAmount(v.abs(), currency);
    if (before > 0 && after > 0) {
      return l.previewOwesMe('${fmt(before)} → ${fmt(after)}');
    }
    if (before < 0 && after < 0) {
      return l.previewIOwe('${fmt(before)} → ${fmt(after)}');
    }
    return '${_directional(l, before, currency)} → ${_directional(l, after, currency)}';
  }

  String _directional(AppLocalizations l, int net, String currency) {
    if (net == 0) return l.previewBalanced;
    final amount = CurrencyService().formatAmount(net.abs(), currency);
    return net > 0 ? l.previewOwesMe(amount) : l.previewIOwe(amount);
  }

  Future<void> _save(AppLocalizations l, LedgerActionKind action) async {
    final amount = _amountCents();
    if (amount <= 0 || _intent == null) return;
    final canAdd = _intent == IntentKind.expense
        ? ref.read(canAddExpenseProvider)
        : ref.read(canAddLedgerRecordProvider);
    if (!canAdd) {
      await showUpgradeSheet(context, ref, reason: l.upgradeFreeLimitReached);
      return;
    }

    setState(() => _saving = true);
    final settings = ref.read(settingsProvider);
    final rate = settings.defaultRate;
    final currency = settings.defaultCurrency;
    final currencyService = CurrencyService();
    final amountTmt = currencyService.toTmt(amount, currency, rate);
    final amountUsd = currencyService.toUsd(amount, currency, rate);
    final now = DateTime.now();
    final id = const Uuid().v4();

    try {
      final contact = _contact ?? widget.prefilledContact;
      if (contact == null) {
        await _saveNoPerson(
          id: id,
          amount: amount,
          amountTmt: amountTmt,
          amountUsd: amountUsd,
          currency: currency,
          rate: rate,
          now: now,
          action: action,
        );
      } else if (_intent == IntentKind.debtPayment) {
        final saved = await _savePayment(
          id: id,
          contactId: contact.id,
          amount: amount,
          amountTmt: amountTmt,
          amountUsd: amountUsd,
          currency: currency,
          rate: rate,
          now: now,
          action: action,
        );
        if (!saved) return;
      } else {
        await _saveEntry(
          id: id,
          contactId: contact.id,
          amount: amount,
          amountTmt: amountTmt,
          amountUsd: amountUsd,
          currency: currency,
          rate: rate,
          now: now,
          action: action,
        );
      }
      await _attachmentController.save(_recordTypeForSave(contact), id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.actionSaved)));
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  int _amountCents() {
    final text = _amountController.text.trim();
    if (text.isEmpty) return 0;
    try {
      return parseMoneyToCents(text);
    } on FormatException {
      return 0;
    }
  }

  String? get _note {
    final value = _noteController.text.trim();
    return value.isEmpty ? null : value;
  }

  String _recordTypeForSave(Contact? contact) {
    if (contact != null) {
      return _intent == IntentKind.debtPayment ? 'payment' : 'entry';
    }
    if (_intent == IntentKind.expense) return 'expense';
    if (_intent == IntentKind.paidNow) return 'entry';
    return 'cash_adjustment';
  }

  Future<void> _saveNoPerson({
    required String id,
    required int amount,
    required int amountTmt,
    required int amountUsd,
    required String currency,
    required double rate,
    required DateTime now,
    required LedgerActionKind action,
  }) async {
    if (_intent == IntentKind.paidNow) {
      await ref.read(entriesDaoProvider).upsert(
            Entry(
              id: id,
              contactId: null,
              entryType: action == LedgerActionKind.goodsOut
                  ? EntryType.receivable
                  : EntryType.payable,
              amount: amount,
              currency: currency,
              rate: rate,
              amountTmt: amountTmt,
              amountUsd: amountUsd,
              settlementType: SettlementType.cash,
              entryDate: now,
              status: EntryStatus.closed,
              note: _note,
              createdAt: now,
              updatedAt: now,
            ),
          );
      return;
    }
    if (_intent == IntentKind.expense) {
      final category = _category;
      if (category == null) return;
      await ref.read(expensesDaoProvider).upsert(
            Expense(
              id: id,
              categoryId: category.id,
              amount: amount,
              currency: currency,
              rate: rate,
              amountTmt: amountTmt,
              amountUsd: amountUsd,
              method: 'cash',
              paidFromCash: true,
              expenseDate: now,
              note: _note,
              createdAt: now,
              updatedAt: now,
            ),
          );
      return;
    }
    final direction = _intent == IntentKind.cashDeposit ? 'in' : 'out';
    await ref.read(kassaDaoProvider).upsert(
          CashAdjustmentsCompanion(
            id: Value(id),
            direction: Value(direction),
            rate: Value(rate),
            amountTmt: Value(amountTmt),
            amountUsd: Value(amountUsd),
            adjustmentDate: Value(now),
            note: Value(_note),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<bool> _savePayment({
    required String id,
    required String contactId,
    required int amount,
    required int amountTmt,
    required int amountUsd,
    required String currency,
    required double rate,
    required DateTime now,
    required LedgerActionKind action,
  }) async {
    final payment = Payment(
      id: id,
      contactId: contactId,
      direction: switch (action) {
        LedgerActionKind.moneyIn ||
        LedgerActionKind.goodsIn =>
          PaymentDirection.received,
        LedgerActionKind.moneyOut ||
        LedgerActionKind.goodsOut =>
          PaymentDirection.sent,
      },
      amount: amount,
      currency: currency,
      rate: rate,
      amountTmt: amountTmt,
      amountUsd: amountUsd,
      method: switch (action) {
        LedgerActionKind.goodsIn ||
        LedgerActionKind.goodsOut =>
          PaymentMethod.goods,
        _ => _paymentMethod,
      },
      paymentDate: now,
      note: _note,
      createdAt: now,
      updatedAt: now,
    );
    final outcome = await runNewPaymentSaveFlow(
      context: context,
      ref: ref,
      payment: payment,
    );
    return outcome.status == PaymentFlowStatus.saved;
  }

  Future<void> _saveEntry({
    required String id,
    required String contactId,
    required int amount,
    required int amountTmt,
    required int amountUsd,
    required String currency,
    required double rate,
    required DateTime now,
    required LedgerActionKind action,
  }) async {
    final isReceivable = action == LedgerActionKind.moneyOut ||
        action == LedgerActionKind.goodsOut;
    final settlement = _intent == IntentKind.paidNow
        ? SettlementType.cash
        : (action == LedgerActionKind.moneyIn ||
                action == LedgerActionKind.moneyOut)
            ? SettlementType.dueCash
            : SettlementType.due;
    await ref.read(entriesDaoProvider).upsert(
          Entry(
            id: id,
            contactId: contactId,
            entryType: isReceivable ? EntryType.receivable : EntryType.payable,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            settlementType: settlement,
            entryDate: now,
            status: settlement == SettlementType.cash
                ? EntryStatus.closed
                : EntryStatus.open,
            note: _note,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/entries/presentation/widgets/add_edit_entry_widgets.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_source_panel.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class AddEditEntryScreen extends ConsumerStatefulWidget {
  final String? entryId;
  final String? preselectedContactId;

  /// Optional initial entry type from the quick-add sheet ('receivable' | 'payable').
  final String? initialType;
  final String? captureId;

  const AddEditEntryScreen({
    super.key,
    this.entryId,
    this.preselectedContactId,
    this.initialType,
    this.captureId,
  });

  @override
  ConsumerState<AddEditEntryScreen> createState() => _AddEditEntryScreenState();
}

class _AddEditEntryScreenState extends ConsumerState<AddEditEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _noteController = TextEditingController();
  late final RecordAttachmentController _attachmentController;

  Contact? _selectedContact;
  EntryType _entryType = EntryType.receivable;
  String _currency = 'TMT';
  DateTime _entryDate = DateTime.now();
  DateTime? _dueDate;
  SettlementType _settlementType = SettlementType.due;

  /// The 90% case is "Aman took goods for 500" — direction, contact, amount,
  /// date, note. The settlement question ("pays later / paid now") and the due
  /// date are visible inline; only currency/rate live behind an "Advanced"
  /// expander, collapsed by default and auto-expanded when a value is
  /// non-default (e.g. editing a USD entry) so nothing is ever hidden.
  bool _showAdvanced = false;

  bool _advancedIsNonDefault() => _currency != 'TMT' || _dueDate != null;

  bool _isSaving = false;
  bool _isLoadingExisting = false;
  bool _isCoreFieldsLocked = false;
  Entry? _existingEntry;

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
    _amountController.addListener(_onAmountChanged);
    // Reveal advanced up-front if the starting state isn't the plain default
    // (e.g. the user's default currency is USD).
    _showAdvanced = _advancedIsNonDefault();

    if (widget.initialType == 'payable') {
      _entryType = EntryType.payable;
    } else if (widget.initialType == 'receivable') {
      _entryType = EntryType.receivable;
    }

    if (widget.entryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExistingEntry());
    } else if (widget.captureId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadCaptureSource());
    }
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _amountController.dispose();
    _rateController.dispose();
    _noteController.dispose();
    _attachmentController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadCaptureSource() async {
    final capture =
        await ref.read(quickCaptureDaoProvider).getById(widget.captureId!);
    if (!mounted || capture?.note == null || _noteController.text.isNotEmpty) {
      return;
    }
    _noteController.text = capture!.note!;
  }

  Future<void> _loadExistingEntry() async {
    setState(() => _isLoadingExisting = true);
    final db = ref.read(appDatabaseProvider);
    final row = await (db.select(db.entries)
          ..where((t) => t.id.equals(widget.entryId!)))
        .getSingleOrNull();

    if (row == null) {
      if (mounted) setState(() => _isLoadingExisting = false);
      return;
    }
    await _attachmentController.load('entry', row.id);

    final contacts = await ref.read(contactsDaoProvider).watchAll().first;
    final selectedContact =
        contacts.where((c) => c.id == row.contactId).firstOrNull;

    if (!mounted) return;

    setState(() {
      _existingEntry = Entry(
        id: row.id,
        contactId: row.contactId,
        entryType: EntryType.values.byName(row.entryType),
        amount: row.amount,
        currency: row.currency,
        rate: row.rate,
        amountTmt: row.amountTmt,
        amountUsd: row.amountUsd,
        settlementType: SettlementType.values.byName(row.settlementType),
        entryDate: row.entryDate,
        dueDate: row.dueDate,
        status: EntryStatus.values.byName(row.status),
        note: row.note,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
      _selectedContact = selectedContact;
      _entryType = EntryType.values.byName(row.entryType);
      _currency = row.currency;
      _entryDate = row.entryDate;
      _dueDate = row.dueDate;
      _settlementType = SettlementType.values.byName(row.settlementType);
      _amountController.text = centsToInputText(row.amount);
      _rateController.text = row.rate.toStringAsFixed(
        row.rate == row.rate.truncateToDouble() ? 0 : 2,
      );
      _noteController.text = row.note ?? '';
      _isCoreFieldsLocked = false;
      _isLoadingExisting = false;
      // Editing a record that uses any non-default advanced value must not hide
      // it: open the expander.
      _showAdvanced = _advancedIsNonDefault();
    });
  }

  /// One-line "Kassa +X / −X" effect shown when the user marks an entry as paid
  /// on the spot — same idea as the payment form's kassa-effect card.
  String _kassaEffectText(AppLocalizations l) {
    final amount = tryParseMoneyToCents(_amountController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 1.0;
    final tmt = CurrencyService().toTmt(amount, _currency, rate);
    final sign = switch (_settlementType) {
      SettlementType.dueCash => _entryType == EntryType.receivable ? '−' : '+',
      _ => _entryType == EntryType.receivable ? '+' : '−',
    };
    return '${l.kassa} $sign${CurrencyService().formatAmount(tmt, 'TMT')}';
  }

  Future<void> _pickDate({required bool isDueDate}) async {
    final initial = isDueDate ? (_dueDate ?? DateTime.now()) : _entryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isDueDate) {
        _dueDate = picked;
      } else {
        _entryDate = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedContact == null) return;

    final l = AppLocalizations.of(context)!;
    if (_existingEntry == null && !ref.read(canAddLedgerRecordProvider)) {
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

    final entry = Entry(
      id: _existingEntry?.id ?? const Uuid().v4(),
      contactId: _selectedContact!.id,
      entryType: _entryType,
      amount: amount,
      currency: _currency,
      rate: rate,
      amountTmt: currencyService.toTmt(amount, _currency, rate),
      amountUsd: currencyService.toUsd(amount, _currency, rate),
      settlementType: _settlementType,
      entryDate: _entryDate,
      dueDate: _dueDate,
      status: _existingEntry?.status ?? EntryStatus.open,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: _existingEntry?.createdAt ?? now,
      updatedAt: now,
    );

    await ref.read(entriesDaoProvider).upsert(entry);
    await _attachmentController.save('entry', entry.id);

    if (_existingEntry == null) {
      if (!mounted) return;

      final settings = ref.read(settingsProvider);
      final credits = await ref
          .read(creditBalancesDaoProvider)
          .getOpenByContact(_selectedContact!.id);

      if (credits.isNotEmpty) {
        if (settings.autoApplyCreditBalance) {
          await _applyCredits(entry, credits);
        } else {
          if (!mounted) return;
          final confirmed = await ConfirmationDialog.show(
            context,
            title: l.applyCreditTitle,
            body: l.applyCreditBody,
            confirmLabel: l.confirm,
            cancelLabel: l.cancel,
          );
          if (confirmed && mounted) {
            await _applyCredits(entry, credits);
          }
        }
      }
    }

    if (_existingEntry == null && widget.captureId != null) {
      await ref.read(quickCaptureDaoProvider).markDone(
            widget.captureId!,
            linkedRecordId: entry.id,
            linkedRecordType: 'entry',
          );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.of(context).pop();
    }
  }

  Future<void> _applyCredits(Entry entry, List credits) async {
    final creditBalancesDao = ref.read(creditBalancesDaoProvider);

    var currentEntry = entry;

    for (final credit in credits) {
      if (currentEntry.status == EntryStatus.closed) break;

      final rate = (credit.currency != currentEntry.currency)
          ? ((credit.currency == 'USD') ? credit.rate : currentEntry.rate)
          : null;

      final result = await creditBalancesDao.applyToEntry(
        credit: credit,
        entry: currentEntry,
        exchangeRate: rate,
      );

      currentEntry = result.updatedEntry;
      if (currentEntry.status != EntryStatus.closed) {
        currentEntry = currentEntry.copyWith(
          amount: (currentEntry.amount - result.appliedAmountEntryCurrency)
              .clamp(0, currentEntry.amount),
          amountTmt: (currentEntry.amountTmt - result.appliedAmountTmt)
              .clamp(0, currentEntry.amountTmt),
          amountUsd: (currentEntry.amountUsd - result.appliedAmountUsd)
              .clamp(0, currentEntry.amountUsd),
        );
      }
    }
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
    final existing = _existingEntry;
    if (existing == null) {
      return amount.isNotEmpty ||
          note.isNotEmpty ||
          _attachmentController.hasChanges ||
          (_selectedContact != null &&
              _selectedContact!.id != widget.preselectedContactId) ||
          _dueDate != null ||
          _settlementType != SettlementType.due;
    }

    final existingRate = existing.rate.toStringAsFixed(
      existing.rate == existing.rate.truncateToDouble() ? 0 : 2,
    );
    return amount != centsToInputText(existing.amount) ||
        note != (existing.note ?? '') ||
        _attachmentController.hasChanges ||
        _selectedContact?.id != existing.contactId ||
        _entryType != existing.entryType ||
        _currency != existing.currency ||
        _entryDate != existing.entryDate ||
        _dueDate != existing.dueDate ||
        _settlementType != existing.settlementType ||
        _rateController.text.trim() != existingRate;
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
            const SizedBox(height: 12),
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
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: contacts.length,
                itemBuilder: (ctx, i) {
                  final c = contacts[i];
                  final isSelected = _selectedContact?.id == c.id;
                  return ListTile(
                    leading: HspAvatar(
                        name: c.name,
                        size: HspAvatarSize.sm,
                        tone: c.id.hashCode),
                    title: Text(
                      c.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: AppColors.text,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selectedContact = c);
                      Navigator.pop(ctx);
                    },
                  );
                },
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
    final l = AppLocalizations.of(context)!;
    final isEditing = widget.entryId != null;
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
          child: Column(
            children: [
              _buildAppBar(l, isEditing),
              Expanded(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Stack(
                    children: [
                      ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                        children: [
                          if (widget.captureId != null) ...[
                            CaptureSourcePanel(captureId: widget.captureId!),
                            const SizedBox(height: 16),
                          ],
                          ..._buildTypeSelector(l),
                          ..._buildSettlementSection(l),
                          ..._buildAmountHero(l),
                          ..._buildDetailsSection(l, contactsAsync),
                          ..._buildNoteSection(l),
                        ],
                      ),
                      ..._buildSaveFooter(l, isEditing),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTypeSelector(AppLocalizations l) {
    return [
      Row(
        children: [
          Expanded(
            child: EntryTypeCard(
              selected: _entryType == EntryType.receivable,
              icon: Icons.arrow_downward_rounded,
              label: l.receivable,
              subtitle: l.receivableSubtitle,
              accentColor: AppColors.primaryDeep,
              bgColor: AppColors.primarySoft,
              iconBgColor: AppColors.primary,
              onTap: _isCoreFieldsLocked
                  ? null
                  : () => setState(() => _entryType = EntryType.receivable),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: EntryTypeCard(
              selected: _entryType == EntryType.payable,
              icon: Icons.arrow_upward_rounded,
              label: l.payable,
              subtitle: l.payableSubtitle,
              accentColor: AppColors.negativeDeep,
              bgColor: AppColors.negativeSoft,
              iconBgColor: AppColors.negative,
              onTap: _isCoreFieldsLocked
                  ? null
                  : () => setState(() => _entryType = EntryType.payable),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildSettlementSection(AppLocalizations l) {
    return [
      Text(
        l.settlementQuestion.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppColors.text3,
        ),
      ),
      const SizedBox(height: 8),
      if (_settlementType == SettlementType.dueCash)
        EntryReadOnlySettlementPill(
          label: _entryType == EntryType.receivable
              ? l.dueCashLentLabel
              : l.dueCashBorrowedLabel,
        )
      else
        HspSegmented<SettlementType>(
          value: _settlementType == SettlementType.cash
              ? SettlementType.cash
              : SettlementType.due,
          options: [
            (SettlementType.due, l.settlementLater),
            (SettlementType.cash, l.settlementNow),
          ],
          onChanged: _isCoreFieldsLocked
              ? (_) {}
              : (v) => setState(() => _settlementType = v),
        ),
      if (_settlementType == SettlementType.cash ||
          _settlementType == SettlementType.dueCash) ...[
        const SizedBox(height: 8),
        EntryKassaEffectHint(
          text: _kassaEffectText(l),
          negative: _settlementType == SettlementType.dueCash
              ? _entryType == EntryType.receivable
              : _entryType == EntryType.payable,
        ),
      ],
      const SizedBox(height: 16),
    ];
  }

  List<Widget> _buildAmountHero(AppLocalizations l) {
    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Column(
          children: [
            Text(
              l.amount.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppColors.text3,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              enabled: !_isCoreFieldsLocked,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
                letterSpacing: -1,
                color: AppColors.text,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: '0',
                hintStyle: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: AppColors.divider,
                ),
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                DecimalTextInputFormatter(decimalRange: 4),
              ],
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
            if (_showAdvanced) const SizedBox(height: 12),
            if (_showAdvanced)
              Center(
                child: HspSegmented<String>(
                  value: _currency,
                  options: const [
                    ('TMT', 'TMT'),
                    ('USD', 'USD'),
                  ],
                  onChanged: _isCoreFieldsLocked
                      ? (_) {}
                      : (v) => setState(() => _currency = v),
                ),
              ),
            if (_showAdvanced && _currency == 'USD') ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(16),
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
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                          color: AppColors.text,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                          suffixText: ' TMT',
                          suffixStyle: TextStyle(
                            fontSize: 12,
                            color: AppColors.text3,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          DecimalTextInputFormatter(
                            decimalRange: 6,
                          ),
                        ],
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
    ];
  }

  List<Widget> _buildDetailsSection(
      AppLocalizations l, AsyncValue<List<Contact>> contactsAsync) {
    return [
      Text(
        l.sectionDetails.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppColors.text3,
        ),
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Column(
          children: [
            // Contact picker
            contactsAsync.when(
              data: (contacts) {
                if (_selectedContact == null &&
                    widget.preselectedContactId != null) {
                  final match = contacts.where(
                    (c) => c.id == widget.preselectedContactId,
                  );
                  if (match.isNotEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted || _selectedContact != null) {
                        return;
                      }
                      setState(() {
                        _selectedContact = match.first;
                      });
                    });
                  }
                }
                return EntryFieldRow(
                  label: l.contact.toUpperCase(),
                  leading: _selectedContact != null
                      ? HspAvatar(
                          name: _selectedContact!.name,
                          size: HspAvatarSize.sm,
                          tone: _selectedContact!.id.hashCode,
                        )
                      : const Icon(Icons.person_rounded,
                          size: 16, color: AppColors.text3),
                  value: _selectedContact?.name ?? l.selectContact,
                  valueColor: _selectedContact != null
                      ? AppColors.text
                      : AppColors.text3,
                  onTap: _isCoreFieldsLocked
                      ? null
                      : () => _showContactPicker(contacts),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(color: AppColors.primary),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const Divider(
                height: 1, indent: 14, endIndent: 14, color: AppColors.divider),

            // Entry date
            EntryFieldRow(
              label: l.entryDate.toUpperCase(),
              leading: const Icon(Icons.calendar_today_rounded,
                  size: 16, color: AppColors.text3),
              value: _dateFmt.format(_entryDate),
              onTap: () => _pickDate(isDueDate: false),
            ),

            const Divider(
                height: 1, indent: 14, endIndent: 14, color: AppColors.divider),

            // Due date — only meaningful for an open
            // ("pays later") debt; a cash-settled entry is
            // closed on the spot so it has no due date.
            if (_settlementType != SettlementType.cash) ...[
              EntryFieldRow(
                label: l.dueDate.toUpperCase(),
                leading: const Icon(Icons.schedule_rounded,
                    size: 16, color: AppColors.text3),
                value: _dueDate != null
                    ? _dateFmt.format(_dueDate!)
                    : l.selectDate,
                valueColor: _dueDate != null ? AppColors.text : AppColors.text3,
                onTap: () => _pickDate(isDueDate: true),
                trailing: _dueDate != null
                    ? IconButton(
                        tooltip: l.delete,
                        onPressed: () => setState(() => _dueDate = null),
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: AppColors.text3),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 44, minHeight: 44),
                      )
                    : null,
              ),
              const Divider(
                  height: 1,
                  indent: 14,
                  endIndent: 14,
                  color: AppColors.divider),
            ],

            // Advanced options toggle: currency/rate live
            // behind here so the common case stays simple.
            EntryFieldRow(
              label: l.advancedOptions.toUpperCase(),
              leading: const Icon(Icons.tune_rounded,
                  size: 16, color: AppColors.text3),
              value: _currency,
              onTap: () => setState(() => _showAdvanced = !_showAdvanced),
              trailing: Icon(
                _showAdvanced
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 18,
                color: AppColors.text3,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // Rate field for TMT (advanced)
      if (_showAdvanced && _currency == 'TMT') ...[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          child: Row(
            children: [
              const Icon(Icons.swap_horiz_rounded,
                  size: 16, color: AppColors.text3),
              const SizedBox(width: 10),
              Text(
                '${l.rate} · 1 USD =',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text2,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 80,
                child: TextFormField(
                  controller: _rateController,
                  enabled: !_isCoreFieldsLocked,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: AppColors.text,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                    suffixText: ' TMT',
                    suffixStyle: TextStyle(
                      fontSize: 12,
                      color: AppColors.text3,
                    ),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    DecimalTextInputFormatter(
                      decimalRange: 6,
                    ),
                  ],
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
        const SizedBox(height: 16),
      ],
    ];
  }

  List<Widget> _buildNoteSection(AppLocalizations l) {
    return [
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: TextFormField(
          controller: _noteController,
          maxLines: 3,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: l.notePlaceholder,
            hintStyle: const TextStyle(color: AppColors.text3),
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
        ),
      ),
      const SizedBox(height: 16),
      RecordAttachmentField(
        controller: _attachmentController,
      ),
    ];
  }

  List<Widget> _buildSaveFooter(AppLocalizations l, bool isEditing) {
    return [
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF071512).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l.total,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text3,
                    ),
                  ),
                  Text(
                    '${_amountController.text.trim().isEmpty ? '0' : _amountController.text.trim()} $_currency',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l.save,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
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
            isEditing ? l.editEntry : l.addEntry,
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

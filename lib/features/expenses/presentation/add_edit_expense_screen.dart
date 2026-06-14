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
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_categories_provider.dart';
import 'package:toy_depderi/features/inbox/presentation/capture_source_panel.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:toy_depderi/features/attachments/presentation/record_attachment_field.dart';

class AddEditExpenseScreen extends ConsumerStatefulWidget {
  final String? expenseId;
  final String? captureId;

  const AddEditExpenseScreen({
    super.key,
    this.expenseId,
    this.captureId,
  });

  @override
  ConsumerState<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _noteController = TextEditingController();
  late final RecordAttachmentController _attachmentController;

  ExpenseCategory? _selectedCategory;
  String _currency = 'TMT';
  DateTime _expenseDate = DateTime.now();
  String _method = 'cash';

  bool _isSaving = false;
  bool _isLoadingExisting = false;
  Expense? _existingExpense;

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

    if (widget.expenseId != null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadExistingExpense());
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

  /// One-line kassa effect: a cash expense leaves the drawer; a bank expense
  /// doesn't touch it. Mirrors the payment form's kassa-effect card.
  String _kassaEffectText(AppLocalizations l) {
    if (_method != 'cash') return l.paymentKassaNoChange;
    final amount = tryParseMoneyToCents(_amountController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 1.0;
    final tmt = CurrencyService().toTmt(amount, _currency, rate);
    return '${l.kassa} −${CurrencyService().formatAmount(tmt, 'TMT')}';
  }

  Future<void> _loadCaptureSource() async {
    final capture =
        await ref.read(quickCaptureDaoProvider).getById(widget.captureId!);
    if (!mounted || capture?.note == null || _noteController.text.isNotEmpty) {
      return;
    }
    _noteController.text = capture!.note!;
  }

  Future<void> _loadExistingExpense() async {
    setState(() => _isLoadingExisting = true);
    final db = ref.read(appDatabaseProvider);
    final row = await (db.select(db.expenses)
          ..where((t) => t.id.equals(widget.expenseId!)))
        .getSingleOrNull();

    if (row == null) {
      if (mounted) setState(() => _isLoadingExisting = false);
      return;
    }
    await _attachmentController.load('expense', row.id);

    final categories =
        await ref.read(expenseCategoriesDaoProvider).watchAll().first;
    final selectedCategory =
        categories.where((c) => c.id == row.categoryId).firstOrNull;

    if (!mounted) return;

    setState(() {
      _existingExpense = Expense(
        id: row.id,
        categoryId: row.categoryId,
        amount: row.amount,
        currency: row.currency,
        rate: row.rate,
        amountTmt: row.amountTmt,
        amountUsd: row.amountUsd,
        method: row.method,
        expenseDate: row.expenseDate,
        note: row.note,
        paidFromCash: row.paidFromCash,
        isDeleted: row.isDeleted,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
      _selectedCategory = selectedCategory;
      _currency = row.currency;
      _expenseDate = row.expenseDate;
      _method = row.method;
      _amountController.text = centsToInputText(row.amount);
      _rateController.text = row.rate.toStringAsFixed(
        row.rate == row.rate.truncateToDouble() ? 0 : 2,
      );
      _noteController.text = row.note ?? '';
      _isLoadingExisting = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expenseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _expenseDate = picked;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) return;

    final l = AppLocalizations.of(context)!;
    if (_existingExpense == null && !ref.read(canAddExpenseProvider)) {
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

    final expense = Expense(
      id: _existingExpense?.id ?? const Uuid().v4(),
      categoryId: _selectedCategory!.id,
      amount: amount,
      currency: _currency,
      rate: rate,
      amountTmt: currencyService.toTmt(amount, _currency, rate),
      amountUsd: currencyService.toUsd(amount, _currency, rate),
      method: _method,
      expenseDate: _expenseDate,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      paidFromCash: _method == 'cash',
      isDeleted: _existingExpense?.isDeleted ?? false,
      createdAt: _existingExpense?.createdAt ?? now,
      updatedAt: now,
    );

    await ref.read(expensesDaoProvider).upsert(expense);
    await _attachmentController.save('expense', expense.id);
    if (_existingExpense == null && widget.captureId != null) {
      await ref.read(quickCaptureDaoProvider).markDone(
            widget.captureId!,
            linkedRecordId: expense.id,
            linkedRecordType: 'expense',
          );
    }

    if (!mounted) return;
    context.pop();
  }

  Future<void> _showCategoryPicker() async {
    await ref.read(expenseCategoriesDaoProvider).ensureDefaultCategories();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _CategoryPickerSheet(
        selectedCategory: _selectedCategory,
        onCategorySelected: (category) {
          setState(() => _selectedCategory = category);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    if (_isLoadingExisting) {
      return Scaffold(
        appBar: AppBar(title: Text(l.loading)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_existingExpense != null ? l.editExpense : l.addExpense),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.captureId != null) ...[
                CaptureSourcePanel(captureId: widget.captureId!),
                const SizedBox(height: 20),
              ],
              // Category picker
              Text(
                l.expenseCategory,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _showCategoryPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedCategory != null
                              ? expenseCategoryLabel(_selectedCategory!, l)
                              : l.selectCategory,
                          style: TextStyle(
                            fontSize: 16,
                            color: _selectedCategory != null
                                ? AppColors.text
                                : AppColors.text2,
                          ),
                        ),
                      ),
                      const Icon(Icons.expand_more, color: AppColors.text2),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Amount
              Text(
                l.expenseAmount,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        hintText: '0.00',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        DecimalTextInputFormatter(decimalRange: 4),
                      ],
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return l.fieldRequired;
                        }
                        final amount = double.tryParse(value!);
                        if (amount == null || amount <= 0) {
                          return l.amountMustBePositive;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  HspSegmented<String>(
                    value: _currency,
                    intrinsic: true,
                    options: const [
                      ('TMT', 'TMT'),
                      ('USD', 'USD'),
                    ],
                    onChanged: (value) {
                      setState(() => _currency = value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Rate (if not TMT)
              if (_currency != 'TMT') ...[
                Text(
                  l.rate,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _rateController,
                  decoration: InputDecoration(
                    hintText: '1.0',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    DecimalTextInputFormatter(decimalRange: 6),
                  ],
                  validator: (value) {
                    final rate = double.tryParse(value ?? '');
                    if (rate == null || rate <= 0) {
                      return l.rateMustBePositive;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
              ],

              // Method
              Text(
                l.expenseMethod,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 8),
              HspSegmented<String>(
                value: _method,
                options: [
                  ('cash', l.expenseMethodCash),
                  ('bank', l.expenseMethodBank),
                ],
                onChanged: (value) {
                  setState(() => _method = value);
                },
              ),
              const SizedBox(height: 12),
              _ExpenseKassaHint(
                text: _kassaEffectText(l),
                neutral: _method != 'cash',
              ),
              const SizedBox(height: 20),

              // Date
              Text(
                l.expenseDate,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _dateFmt.format(_expenseDate),
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      const Icon(Icons.calendar_today,
                          size: 20, color: AppColors.text2),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Note (optional)
              Text(
                l.expenseNote,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  hintText: l.expenseNote,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
                minLines: 1,
              ),
              const SizedBox(height: 20),
              RecordAttachmentField(
                controller: _attachmentController,
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.text2,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          l.save,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet for picking expense categories.
class _CategoryPickerSheet extends ConsumerStatefulWidget {
  final ExpenseCategory? selectedCategory;
  final Function(ExpenseCategory) onCategorySelected;

  const _CategoryPickerSheet({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  ConsumerState<_CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<_CategoryPickerSheet> {
  String _newCategoryName = '';
  bool _isCreatingCategory = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final categories = ref.watch(allExpenseCategoriesProvider);

    return categories.when(
      data: (cats) => _buildSheet(context, l, cats),
      loading: () => _buildStatusSheet(
        context,
        child: const CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, st) => _buildStatusSheet(
        context,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l.genericError(e.toString()),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.text),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSheet(
    BuildContext context, {
    required Widget child,
  }) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.5;

    return SafeArea(
      top: false,
      child: Container(
        height: maxHeight,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  Widget _buildSheet(
    BuildContext context,
    AppLocalizations l,
    List<ExpenseCategory> categories,
  ) {
    final sortedCategories = List.from(categories)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
              child: Column(
                children: [
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.selectCategory,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.text2,
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Flexible(
              child: sortedCategories.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l.selectCategory,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.text2,
                          ),
                        ),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 72,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                      ),
                      itemCount: sortedCategories.length,
                      itemBuilder: (context, index) {
                        final category = sortedCategories[index];
                        final isSelected =
                            widget.selectedCategory?.id == category.id;

                        return _CategoryOptionTile(
                          category: category,
                          label: expenseCategoryLabel(category, l),
                          isSelected: isSelected,
                          onTap: () => widget.onCategorySelected(category),
                        );
                      },
                    ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                18 + bottomInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.newCategory,
                    style: AppTextStyles.bodyStrong,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (value) =>
                              setState(() => _newCategoryName = value),
                          decoration: InputDecoration(
                            hintText: l.expenseCategory,
                            prefixIcon: const Icon(
                              Icons.add_circle_outline_rounded,
                              color: AppColors.text3,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 52,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _newCategoryName.trim().isEmpty ||
                                  _isCreatingCategory
                              ? null
                              : () => _createCategory(context),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(52, 52),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: _isCreatingCategory
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : const Icon(Icons.arrow_forward_rounded,
                                  size: 22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createCategory(BuildContext context) async {
    // final l = AppLocalizations.of(context)!;
    final name = _newCategoryName.trim();
    if (name.isEmpty) return;

    setState(() => _isCreatingCategory = true);
    try {
      final category =
          await ref.read(createCustomCategoryProvider(name).future);
      if (!mounted) return;
      widget.onCategorySelected(category);
    } finally {
      if (mounted) {
        setState(() => _isCreatingCategory = false);
      }
    }
  }
}

class _CategoryOptionTile extends StatelessWidget {
  final ExpenseCategory category;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryOptionTile({
    required this.category,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = _categoryIcon(category);

    return Material(
      color: isSelected ? AppColors.primarySoft : AppColors.surfaceSoft,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.divider,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected ? Colors.white : AppColors.primaryDeep,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static IconData _categoryIcon(ExpenseCategory category) {
    switch (category.presetKey ?? category.iconKey) {
      case 'rent':
      case 'icon_rent':
        return Icons.home_work_rounded;
      case 'transport':
      case 'icon_transport':
        return Icons.directions_car_rounded;
      case 'utilities':
      case 'icon_utilities':
        return Icons.bolt_rounded;
      case 'wages':
      case 'icon_wages':
        return Icons.payments_rounded;
      case 'goods':
      case 'icon_goods':
        return Icons.inventory_2_rounded;
      case 'food':
      case 'icon_food':
        return Icons.restaurant_rounded;
      case 'communication':
      case 'icon_communication':
        return Icons.phone_in_talk_rounded;
      case 'other':
      case 'icon_other':
        return Icons.more_horiz_rounded;
      default:
        return Icons.sell_rounded;
    }
  }
}

// ── Kassa effect hint ───────────────────────────────────────────────────────

/// A one-line note showing how this expense moves the cash drawer: a cash
/// expense subtracts from the kassa, a bank expense leaves it unchanged.
class _ExpenseKassaHint extends StatelessWidget {
  final String text;
  final bool neutral;

  const _ExpenseKassaHint({required this.text, required this.neutral});

  @override
  Widget build(BuildContext context) {
    final bg = neutral ? AppColors.surfaceSoft : AppColors.negativeSoft;
    final fg = neutral ? AppColors.text2 : AppColors.negativeDeep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(neutral ? Icons.remove_rounded : Icons.north_rounded,
              size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

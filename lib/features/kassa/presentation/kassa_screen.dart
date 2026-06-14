import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/core/widgets/decimal_text_input_formatter.dart';
import 'package:toy_depderi/features/kassa/domain/kassa_ledger.dart';
import 'package:toy_depderi/features/kassa/presentation/cash_adjustment_sheet.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class KassaScreen extends ConsumerWidget {
  const KassaScreen({super.key});

  static final _dateFmt = DateFormat('dd.MM.yyyy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(title: Text(l.kassa), elevation: 0),
      body: SafeArea(
        child: _KassaBody(l: l),
      ),
    );
  }
}

/// Scaffold-less kassa content for embedding (Hasaplar sub-tab). Includes the
/// cash-in button inline because the embedder has no FAB slot.
class KassaView extends ConsumerWidget {
  const KassaView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return _KassaBody(l: l);
  }
}

class _KassaBody extends ConsumerWidget {
  final AppLocalizations l;
  const _KassaBody({required this.l});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(kassaPeriodProvider);
    final ledger = ref.watch(kassaLedgerProvider);
    final openingCashTmt =
        ref.watch(settingsProvider.select((s) => s.openingCashTmt));
    final cur = CurrencyService();
    String fmt(int cents) => cur.formatAmount(cents, 'TMT');

    // Fresh kassa with no opening balance set yet → ask the one question that
    // matters before anything else: how much cash is in the drawer right now.
    final needsSetup = ledger.events.isEmpty && openingCashTmt == 0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: HspSegmented<KassaPeriod>(
            value: period,
            options: [
              (KassaPeriod.today, l.today),
              (KassaPeriod.week, l.thisWeek),
              (KassaPeriod.month, l.thisMonth),
              (KassaPeriod.all, l.all),
            ],
            onChanged: (v) => ref.read(kassaPeriodProvider.notifier).state = v,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: _BalanceHero(
            balanceLabel: l.kassaBalance,
            balance: fmt(ledger.closingBalanceTmt),
            inLabel: l.cashIn,
            inAmount: fmt(ledger.totalInTmt),
            outLabel: l.cashOut,
            outAmount: fmt(ledger.totalOutTmt),
          ),
        ),
        if (!needsSetup)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    showKassaCountSheet(context, ref, ledger.closingBalanceTmt),
                icon: const Icon(Icons.calculate_outlined, size: 18),
                label: Text(l.kassaCountAction),
              ),
            ),
          ),
        Expanded(
          child: needsSetup
              ? _KassaSetupCard(l: l)
              : ledger.events.isEmpty
                  ? EmptyStateWidget(message: l.kassaEmpty)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      children: _buildRows(context, ref, ledger, fmt),
                    ),
        ),
      ],
    );
  }

  List<Widget> _buildRows(
    BuildContext context,
    WidgetRef ref,
    KassaLedger ledger,
    String Function(int) fmt,
  ) {
    final rows = <Widget>[];
    DateTime? previousDay;
    for (final event in ledger.events) {
      final day = DateUtils.dateOnly(event.date);
      if (previousDay == null || day != previousDay) {
        rows.add(
          Padding(
            padding: EdgeInsets.only(
              top: rows.isEmpty ? 4 : 18,
              bottom: 8,
              left: 4,
            ),
            child: Text(
              KassaScreen._dateFmt.format(day),
              style: const TextStyle(
                color: AppColors.text3,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
        previousDay = day;
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _KassaRow(
            event: event,
            amountText: fmt(event.signedAmountTmt.abs()),
            balanceText: fmt(event.runningBalanceTmt),
            dateText: KassaScreen._dateFmt.format(event.date),
            label: _kindLabel(event.kind, l),
            onTap: () => _onRowTap(context, ref, event),
          ),
        ),
      );
    }
    return rows;
  }

  String _kindLabel(KassaSourceKind kind, AppLocalizations l) => switch (kind) {
        KassaSourceKind.entryIn => l.kassaKindSale,
        KassaSourceKind.entryOut => l.kassaRowCashBuy,
        KassaSourceKind.dueCashOut => l.dueCashLentLabel,
        KassaSourceKind.dueCashIn => l.dueCashBorrowedLabel,
        KassaSourceKind.paymentIn => l.kassaKindPaymentIn,
        KassaSourceKind.paymentOut => l.kassaKindPaymentOut,
        KassaSourceKind.expenseOut => l.expensesTitle,
        KassaSourceKind.adjustmentIn => l.adjustmentInLabel,
        KassaSourceKind.adjustmentOut => l.adjustmentOutLabel,
      };

  Future<void> _onRowTap(
      BuildContext context, WidgetRef ref, KassaEvent e) async {
    switch (e.kind) {
      case KassaSourceKind.entryIn:
      case KassaSourceKind.entryOut:
      case KassaSourceKind.dueCashOut:
      case KassaSourceKind.dueCashIn:
        context.push('/app/entries/${e.id}/edit');
      case KassaSourceKind.paymentIn:
      case KassaSourceKind.paymentOut:
        context.push('/app/payments/${e.id}/edit');
      case KassaSourceKind.expenseOut:
        context.push('/app/expenses/${e.id}/edit');
      case KassaSourceKind.adjustmentIn:
      case KassaSourceKind.adjustmentOut:
        final l = AppLocalizations.of(context)!;
        final action = await showModalBottomSheet<_AdjustmentAction>(
          context: context,
          builder: (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l.edit),
                  onTap: () => Navigator.pop(
                    sheetContext,
                    _AdjustmentAction.edit,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: Text(l.delete),
                  onTap: () => Navigator.pop(
                    sheetContext,
                    _AdjustmentAction.delete,
                  ),
                ),
              ],
            ),
          ),
        );
        if (!context.mounted || action == null) return;
        if (action == _AdjustmentAction.edit) {
          final adjustment = await ref.read(kassaDaoProvider).getById(e.id);
          if (adjustment != null && context.mounted) {
            await showCashAdjustmentSheet(
              context,
              ref,
              existing: adjustment,
            );
          }
          return;
        }
        final confirmed = await ConfirmationDialog.show(
          context,
          title: l.delete,
          body: l.moveToRecycleBinQuestion,
          confirmLabel: l.delete,
        );
        if (confirmed) {
          await ref.read(kassaDaoProvider).softDelete(e.id);
        }
    }
  }
}

class _BalanceHero extends StatelessWidget {
  final String balanceLabel;
  final String balance;
  final String inLabel;
  final String inAmount;
  final String outLabel;
  final String outAmount;

  const _BalanceHero({
    required this.balanceLabel,
    required this.balance,
    required this.inLabel,
    required this.inAmount,
    required this.outLabel,
    required this.outAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(balanceLabel,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(balance,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 30,
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                    label: inLabel, value: inAmount, icon: Icons.south_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                    label: outLabel,
                    value: outAmount,
                    icon: Icons.north_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _MiniStat(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.onDarkTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.onPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w600)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KassaRow extends StatelessWidget {
  final KassaEvent event;
  final String amountText;
  final String balanceText;
  final String dateText;
  final String label;
  final VoidCallback onTap;

  const _KassaRow({
    required this.event,
    required this.amountText,
    required this.balanceText,
    required this.dateText,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isIn = event.signedAmountTmt >= 0;
    final color = isIn ? AppColors.primary : AppColors.negativeOn;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isIn ? AppColors.primarySoft : AppColors.negativeSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(isIn ? Icons.south_rounded : Icons.north_rounded,
                    size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    if (event.contactName != null &&
                        event.contactName!.trim().isNotEmpty)
                      Text(
                        event.contactName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text2),
                      ),
                    if (event.note != null && event.note!.trim().isNotEmpty)
                      Text(
                        event.note!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.text2),
                      ),
                    Text(dateText,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.text3)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${isIn ? '+' : '−'}$amountText',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: color)),
                  Text(balanceText,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.text3)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _AdjustmentAction { edit, delete }

// ── Sanadym (count the drawer, book the difference) ─────────────────────────

/// Opens the "I counted the cash" sheet. The user types what is physically in
/// the drawer; we book a single adjustment for the gap against the book
/// balance so the kassa matches reality.
Future<void> showKassaCountSheet(
  BuildContext context,
  WidgetRef ref,
  int bookBalanceTmt,
) {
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
      child: _KassaCountForm(bookBalanceTmt: bookBalanceTmt),
    ),
  );
}

class _KassaCountForm extends ConsumerStatefulWidget {
  final int bookBalanceTmt;
  const _KassaCountForm({required this.bookBalanceTmt});

  @override
  ConsumerState<_KassaCountForm> createState() => _KassaCountFormState();
}

class _KassaCountFormState extends ConsumerState<_KassaCountForm> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context)!;
    final counted = tryParseMoneyToCents(_controller.text) ?? 0;
    final diff = counted - widget.bookBalanceTmt;

    if (diff != 0) {
      final now = DateTime.now();
      await ref.read(kassaDaoProvider).upsert(
            CashAdjustmentsCompanion(
              id: Value(const Uuid().v4()),
              direction: Value(diff > 0 ? 'in' : 'out'),
              rate: const Value(1.0),
              amountTmt: Value(diff.abs()),
              amountUsd: const Value(0),
              adjustmentDate: Value(now),
              note: Value(l.kassaCountNote),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }

    if (!mounted) return;
    final cur = CurrencyService();
    final message = diff == 0
        ? '${l.kassa} ✓'
        : '${l.kassa} ${diff > 0 ? '+' : '−'}${cur.formatAmount(diff.abs(), 'TMT')}';
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cur = CurrencyService();
    return SafeArea(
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
              Text(l.kassaCountPrompt,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                '${l.kassaBalance}: ${cur.formatAmount(widget.bookBalanceTmt, 'TMT')}',
                style: const TextStyle(fontSize: 13, color: AppColors.text3),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _controller,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text),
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
                  if (double.tryParse(v) == null) return l.fieldRequired;
                  return null;
                },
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
    );
  }
}

// ── First-run opening balance ───────────────────────────────────────────────

/// Shown in place of the empty state when the kassa has never been used and no
/// opening balance is set. Captures the single most important number first.
class _KassaSetupCard extends ConsumerStatefulWidget {
  final AppLocalizations l;
  const _KassaSetupCard({required this.l});

  @override
  ConsumerState<_KassaSetupCard> createState() => _KassaSetupCardState();
}

class _KassaSetupCardState extends ConsumerState<_KassaSetupCard> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final text = _controller.text.trim();
    if (text.isEmpty || double.tryParse(text.replaceAll(',', '.')) == null) {
      return;
    }
    setState(() => _saving = true);
    final cents = parseMoneyToCents(text);
    await ref.read(settingsProvider.notifier).setOpeningCashTmt(cents);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.savings_outlined,
                  size: 40, color: AppColors.primary),
              const SizedBox(height: 14),
              Text(
                l.kassaSetupPrompt,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: false,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: '0',
                  suffixText: ' TMT',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [DecimalTextInputFormatter(decimalRange: 2)],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _saving ? null : _start,
                  child: Text(l.kassaSetupStart),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

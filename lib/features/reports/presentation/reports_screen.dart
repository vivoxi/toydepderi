import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/services/export_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/amount_display_widget.dart';
import 'package:toy_depderi/features/expenses/presentation/expenses_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() fn) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  ExportService get _export => ExportService();

  Future<void> _doBackup() =>
      _run(() => ref.read(backupServiceProvider).export());

  Future<void> _doImport() => _run(() async {
        final l10n = AppLocalizations.of(context)!;
        final path = await ref.read(backupServiceProvider).pickBackupFile();
        if (path == null) return;

        if (!mounted) return;
        final confirmed = await _showConfirmSheet(
          context,
          title: l10n.confirmFileRestoreTitle,
          body: l10n.confirmRestoreBody,
          confirmLabel: l10n.restore,
          cancelLabel: l10n.cancel,
          destructive: true,
        );
        if (!confirmed) return;

        await ref.read(backupServiceProvider).importFromFile(path);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.fileRestoreSuccess)),
          );
        }
      });

  Future<void> _doExcelExport() => _run(() async {
        final entitlement = ref.read(entitlementProvider);
        final l10n = AppLocalizations.of(context)!;

        // Gate Excel export on Pro
        if (!entitlement.can(ProFeature.excelExport)) {
          if (mounted) {
            await showUpgradeSheet(
              context,
              ref,
              reason: l10n.upgradeExcelExport,
            );
          }
          return;
        }

        final db = ref.read(appDatabaseProvider);
        final contactRows = await db.select(db.contacts).get();
        final entryRows = await db.select(db.entries).get();
        final paymentRows = await db.select(db.payments).get();
        final expenseRows = await db.select(db.expenses).get();
        final expenseCategoryRows = await db.select(db.expenseCategories).get();

        final contacts = contactRows
            .map((r) => Contact(
                  id: r.id,
                  name: r.name,
                  phone: r.phone,
                  type: _contactType(r.type),
                  note: r.note,
                  isFavorite: r.isFavorite,
                  createdAt: r.createdAt,
                  updatedAt: r.updatedAt,
                ))
            .toList();

        final entries = entryRows
            .map((r) => Entry(
                  id: r.id,
                  contactId: r.contactId,
                  entryType: _entryType(r.entryType),
                  amount: r.amount,
                  currency: r.currency,
                  rate: r.rate,
                  amountTmt: r.amountTmt,
                  amountUsd: r.amountUsd,
                  settlementType: _settlementType(r.settlementType),
                  entryDate: r.entryDate,
                  dueDate: r.dueDate,
                  status: _entryStatus(r.status),
                  note: r.note,
                  isDeleted: r.isDeleted,
                  createdAt: r.createdAt,
                  updatedAt: r.updatedAt,
                ))
            .toList();

        final payments = paymentRows
            .map((r) => Payment(
                  id: r.id,
                  contactId: r.contactId,
                  direction: _paymentDirection(r.paymentDirection),
                  amount: r.amount,
                  currency: r.currency,
                  rate: r.rate,
                  amountTmt: r.amountTmt,
                  amountUsd: r.amountUsd,
                  method: _paymentMethod(r.method),
                  paymentDate: r.paymentDate,
                  note: r.note,
                  isDeleted: r.isDeleted,
                  createdAt: r.createdAt,
                  updatedAt: r.updatedAt,
                ))
            .toList();

        final expenses = expenseRows
            .map((r) => Expense(
                  id: r.id,
                  categoryId: r.categoryId,
                  amount: r.amount,
                  currency: r.currency,
                  rate: r.rate,
                  amountTmt: r.amountTmt,
                  amountUsd: r.amountUsd,
                  method: r.method,
                  expenseDate: r.expenseDate,
                  note: r.note,
                  paidFromCash: r.paidFromCash,
                  isDeleted: r.isDeleted,
                  createdAt: r.createdAt,
                  updatedAt: r.updatedAt,
                ))
            .toList();

        final expenseCategories = expenseCategoryRows
            .map((r) => ExpenseCategory(
                  id: r.id,
                  presetKey: r.presetKey,
                  customName: r.customName,
                  iconKey: r.iconKey,
                  sortOrder: r.sortOrder,
                  isArchived: r.isArchived,
                  createdAt: r.createdAt,
                  updatedAt: r.updatedAt,
                  localUpdatedAt: r.localUpdatedAt,
                ))
            .toList();

        await _export.exportEntriesExcel(
          contacts: contacts,
          entries: entries,
          payments: payments,
          expenses: expenses,
          expenseCategories: expenseCategories,
          l10n: l10n,
        );
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);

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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    l10n.reports,
                    style: AppTextStyles.title,
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: _busy
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      children: [
                        // ── Expenses by category section (hidden when the
                        // expense-tracking feature is switched off in Settings)
                        if (settings.expensesEnabled) ...[
                          _SectionLabel(label: l10n.expensesByCategory),
                          const SizedBox(height: 8),
                          _ExpensesBreakdownCard(
                              l10n: l10n, settings: settings),
                          const SizedBox(height: 24),
                        ],

                        // ── Export section
                        _SectionLabel(label: l10n.exportSection),
                        const SizedBox(height: 8),
                        _ActionCard(
                          icon: Icons.table_chart_rounded,
                          iconVariant: HspIconBoxVariant.info,
                          title: l10n.excelFile,
                          subtitle: l10n.allEntriesExcel,
                          trailing: const Icon(Icons.chevron_right_rounded,
                              size: 18, color: AppColors.text3),
                          onTap: _doExcelExport,
                        ),

                        const SizedBox(height: 24),

                        // ── Backup section
                        _SectionLabel(label: l10n.backupSection),
                        const SizedBox(height: 8),
                        _ActionCard(
                          icon: Icons.file_download_outlined,
                          iconVariant: HspIconBoxVariant.primary,
                          title: l10n.backupNow,
                          subtitle: l10n.jsonBackupSubtitle,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.backupCreateAction,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ),
                          onTap: _doBackup,
                        ),
                        const SizedBox(height: 10),
                        _ActionCard(
                          icon: Icons.file_upload_outlined,
                          iconVariant: HspIconBoxVariant.negative,
                          title: l10n.restoreFromFile,
                          subtitle: l10n.restoreReplacesCurrentData,
                          subtitleColor: AppColors.negativeOn,
                          trailing: const Icon(Icons.chevron_right_rounded,
                              size: 18, color: AppColors.text3),
                          onTap: _doImport,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppColors.text3,
        ),
      ),
    );
  }
}

// ── Action card ──────────────────────────────────────────────────────────────

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final HspIconBoxVariant iconVariant;
  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final Widget trailing;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.icon,
    required this.iconVariant,
    required this.title,
    required this.subtitle,
    this.subtitleColor,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          children: [
            HspIconBox(
              icon: icon,
              variant: iconVariant,
              size: 38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: subtitleColor ?? AppColors.text3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}

// ── Confirm sheet (design system style) ──────────────────────────────────────

Future<bool> _showConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final iconVariant =
      destructive ? HspIconBoxVariant.negative : HspIconBoxVariant.warning;
  final confirmColor = destructive ? AppColors.negative : AppColors.warning;
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            HspIconBox(
              icon: Icons.warning_amber_rounded,
              variant: iconVariant,
              size: 60,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.text2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.text2,
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        cancelLabel ?? AppLocalizations.of(context)!.cancel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        confirmLabel ?? AppLocalizations.of(context)!.confirm,
                        style: const TextStyle(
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
      ),
    ),
  );
  return result ?? false;
}

// ── Expenses breakdown card ─────────────────────────────────────────────────

class _ExpensesBreakdownCard extends ConsumerWidget {
  final AppLocalizations l10n;
  final dynamic settings;

  const _ExpensesBreakdownCard({
    required this.l10n,
    required this.settings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdown = ref.watch(categoryBreakdownProvider);

    return breakdown.when(
      loading: () => const SizedBox(
        height: 100,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) {
          return SizedBox(
            height: 100,
            child: Center(
              child: Text(
                l10n.emptyExpenses,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.text2,
                ),
              ),
            ),
          );
        }

        final totalAmount =
            items.fold<int>(0, (sum, item) => sum + item.amount);

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.expensesByCategory,
                style: AppTextStyles.bodyStrong,
              ),
              const SizedBox(height: 12),
              ...items.asMap().entries.map((entry) {
                final item = entry.value;
                final isLast = entry.key == items.length - 1;
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.categoryName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.sharePercent.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.text3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AmountDisplayWidget(
                          amount: item.amount,
                          currency: settings.displayCurrency,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    if (!isLast)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, color: AppColors.divider),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.total,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  AmountDisplayWidget(
                    amount: totalAmount,
                    currency: settings.displayCurrency,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Domain enum helpers ────────────────────────────────────────────────────────

ContactType _contactType(String v) => ContactType.values.byName(v);
EntryType _entryType(String v) => EntryType.values.byName(v);
EntryStatus _entryStatus(String v) => EntryStatus.values.byName(v);
SettlementType _settlementType(String v) => SettlementType.values.byName(v);
PaymentDirection _paymentDirection(String v) =>
    PaymentDirection.values.byName(v);
PaymentMethod _paymentMethod(String v) => PaymentMethod.values.byName(v);

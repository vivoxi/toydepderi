import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/export_service.dart';
import 'package:toy_depderi/core/services/ledger_export_data.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

/// Opens the "share account export" sheet: pick a format (PDF statement or
/// Excel workbook) and the document language, then share via the OS sheet.
Future<void> showShareExportSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const ShareExportSheet(),
  );
}

enum _ExportFormat { pdf, excel }

class ShareExportSheet extends ConsumerStatefulWidget {
  const ShareExportSheet({super.key});

  @override
  ConsumerState<ShareExportSheet> createState() => _ShareExportSheetState();
}

class _ShareExportSheetState extends ConsumerState<ShareExportSheet> {
  _ExportFormat _format = _ExportFormat.pdf;
  late String _lang;
  bool _busy = false;

  static const _languages = ['tk', 'ru'];

  @override
  void initState() {
    super.initState();
    // Default to the language the app is currently showing.
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    _lang = _languages.contains(code) ? code : 'tk';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    if (_languages.contains(code) && !_touchedLang) _lang = code;
  }

  bool _touchedLang = false;

  String _languageLabel(String code, AppLocalizations l10n) =>
      code == 'ru' ? l10n.russian : l10n.turkmen;

  Future<void> _share() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;

    // Exporting the account statement — PDF or Excel — is a Pro feature.
    if (!ref.read(entitlementProvider).can(ProFeature.excelExport)) {
      await showUpgradeSheet(
        context,
        ref,
        reason: _format == _ExportFormat.excel
            ? l10n.upgradeExcelExport
            : l10n.upgradeProFeature,
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final docL10n = lookupAppLocalizations(Locale(_lang));
      final displayCurrency = ref.read(settingsProvider).displayCurrency;
      final data = await loadLedgerExportData(ref);
      final export = ExportService();

      if (_format == _ExportFormat.pdf) {
        await export.exportAccountStatementPdf(
          contacts: data.contacts,
          entries: data.entries,
          payments: data.payments,
          l10n: docL10n,
          displayCurrency: displayCurrency,
        );
      } else {
        await export.exportEntriesExcel(
          contacts: data.contacts,
          entries: data.entries,
          payments: data.payments,
          expenses: data.expenses,
          expenseCategories: data.expenseCategories,
          l10n: docL10n,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Text(
              l10n.shareExport,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.shareExportDesc,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.text2,
              ),
            ),
            const SizedBox(height: 20),

            // ── Format ──
            Text(l10n.exportFormat, style: _sectionStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _FormatCard(
                    icon: Icons.picture_as_pdf_rounded,
                    title: l10n.pdfStatement,
                    subtitle: l10n.pdfStatementDesc,
                    selected: _format == _ExportFormat.pdf,
                    onTap: () => setState(() => _format = _ExportFormat.pdf),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _FormatCard(
                    icon: Icons.table_chart_rounded,
                    title: l10n.excelFile,
                    subtitle: l10n.allEntriesExcel,
                    selected: _format == _ExportFormat.excel,
                    onTap: () => setState(() => _format = _ExportFormat.excel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Language ──
            Text(l10n.documentLanguage, style: _sectionStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final code in _languages) ...[
                  _LangChip(
                    label: _languageLabel(code, l10n),
                    selected: _lang == code,
                    onTap: () => setState(() {
                      _lang = code;
                      _touchedLang = true;
                    }),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 24),

            // ── Share button ──
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _busy ? null : _share,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(l10n.shareExport),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _sectionStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.text3,
    letterSpacing: 0.6,
  );
}

class _FormatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _FormatCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surfaceSoft,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon,
                  size: 26,
                  color: selected ? AppColors.primary : AppColors.text2),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceSoft,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Per-contact share sheet ──────────────────────────────────────────────────

/// Opens the share sheet for a single contact: pick the document language and
/// share that contact's statement as a PDF.
Future<void> showContactShareSheet(
    BuildContext context, WidgetRef ref, Contact contact) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => ContactShareSheet(contact: contact),
  );
}

class ContactShareSheet extends ConsumerStatefulWidget {
  final Contact contact;
  const ContactShareSheet({super.key, required this.contact});

  @override
  ConsumerState<ContactShareSheet> createState() => _ContactShareSheetState();
}

class _ContactShareSheetState extends ConsumerState<ContactShareSheet> {
  static const _languages = ['tk', 'ru'];
  late String _lang;
  bool _busy = false;
  bool _touchedLang = false;

  @override
  void initState() {
    super.initState();
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    _lang = _languages.contains(code) ? code : 'tk';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    if (_languages.contains(code) && !_touchedLang) _lang = code;
  }

  String _languageLabel(String code, AppLocalizations l10n) =>
      code == 'ru' ? l10n.russian : l10n.turkmen;

  Future<void> _share() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;

    // Statement sharing is a Pro feature.
    if (!ref.read(entitlementProvider).can(ProFeature.iouSharing)) {
      await showUpgradeSheet(context, ref, reason: l10n.upgradeIouSharing);
      return;
    }

    setState(() => _busy = true);
    try {
      final docL10n = lookupAppLocalizations(Locale(_lang));
      final displayCurrency = ref.read(settingsProvider).displayCurrency;
      final id = widget.contact.id;
      final entries = await ref.read(entriesByContactProvider(id).future);
      final payments = await ref.read(paymentsByContactProvider(id).future);
      await ExportService().exportContactPdf(
        contact: widget.contact,
        entries: entries,
        payments: payments,
        l10n: docL10n,
        displayCurrency: displayCurrency,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Text(
              l10n.shareExport,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.contact.name} · ${l10n.pdfStatement}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.text2,
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.documentLanguage,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text3,
                  letterSpacing: 0.6,
                )),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final code in _languages) ...[
                  _LangChip(
                    label: _languageLabel(code, l10n),
                    selected: _lang == code,
                    onTap: () => setState(() {
                      _lang = code;
                      _touchedLang = true;
                    }),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _busy ? null : _share,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(l10n.shareExport),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

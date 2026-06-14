import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:excel/excel.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/utils/money.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_statement.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/expenses/presentation/expense_category_label.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ExportService {
  static final _dateFmt = DateFormat('yyyy-MM-dd');
  static final _numFmt = NumberFormat('#,##0.00');

  // Noto Sans covers Cyrillic and Latin Extended (Turkmen diacritics ň/ý/ş/ž).
  // The fonts are bundled assets (not fetched at runtime) so PDF statements
  // render correctly even with no network — this app is offline-first.
  static pw.Font? _baseFont;
  static pw.Font? _boldFont;

  static Future<pw.ThemeData> _pdfTheme() async {
    _baseFont ??=
        pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
    _boldFont ??=
        pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
    return pw.ThemeData.withFont(base: _baseFont!, bold: _boldFont!);
  }

  // ── PDF: contact statement ─────────────────────────────────────────────────

  Future<void> exportContactPdf({
    required Contact contact,
    required List<Entry> entries,
    required List<Payment> payments,
    required AppLocalizations l10n,
    String displayCurrency = 'TMT',
  }) async {
    await _shareFile(
      data: await buildContactPdfBytes(
        contact: contact,
        entries: entries,
        payments: payments,
        l10n: l10n,
        displayCurrency: displayCurrency,
      ),
      filename:
          'statement_${contact.name}_${_dateFmt.format(DateTime.now())}.pdf',
      mimeType: 'application/pdf',
    );
  }

  /// Builds the contact-statement PDF and returns its bytes. Kept separate from
  /// [exportContactPdf] (which also shares the file) so it is testable without
  /// platform channels — and so the embedded-font rendering can be verified.
  Future<List<int>> buildContactPdfBytes({
    required Contact contact,
    required List<Entry> entries,
    required List<Payment> payments,
    required AppLocalizations l10n,
    String displayCurrency = 'TMT',
  }) async {
    final pdf = pw.Document(theme: await _pdfTheme());
    // Use the same display-currency snapshot the in-app UI uses, so a mixed
    // TMT/USD account reconciles to a single combined figure (not two separate
    // currency totals).
    int amt(int tmt, int usd) => displayCurrency == 'USD' ? usd : tmt;
    final cur = displayCurrency;

    final activeEntries = entries.where((e) => !e.isDeleted).toList();
    final activePayments = payments.where((p) => !p.isDeleted).toList();

    final totalReceivable = activeEntries
        .where((e) => e.entryType.name == 'receivable')
        .fold<int>(0, (s, e) => s + amt(e.amountTmt, e.amountUsd));
    final totalPayable = activeEntries
        .where((e) => e.entryType.name == 'payable')
        .fold<int>(0, (s, e) => s + amt(e.amountTmt, e.amountUsd));
    final paymentsReceived = activePayments
        .where((p) => p.direction.name == 'received')
        .fold<int>(0, (s, p) => s + amt(p.amountTmt, p.amountUsd));
    final paymentsSent = activePayments
        .where((p) => p.direction.name == 'sent')
        .fold<int>(0, (s, p) => s + amt(p.amountTmt, p.amountUsd));
    // Net owed to the user. Matches the in-app headline: receivables and
    // outbound payments increase it; payables and inbound payments decrease it.
    final net =
        totalReceivable - totalPayable - paymentsReceived + paymentsSent;
    final netLabel = net >= 0
        ? l10n.statementOwedToYou('${_formatCents(net)} $cur')
        : l10n.statementYouOwe('${_formatCents(net.abs())} $cur');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          // Header: contact name + statement label + date
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    contact.name,
                    style: pw.TextStyle(
                        fontSize: 20, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(l10n.statementTitle,
                      style: const pw.TextStyle(
                          fontSize: 12, color: PdfColors.grey700)),
                  if (contact.phone != null && contact.phone!.isNotEmpty)
                    pw.Text('${l10n.phone}: ${contact.phone}',
                        style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.Text('Toý depderi',
                  style: pw.TextStyle(
                      fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(l10n.statementDate(_dateFmt.format(DateTime.now())),
              style:
                  const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          pw.SizedBox(height: 12),

          // Summary block: totals + the bottom-line sentence
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(children: [
                  pw.Expanded(
                      child: pw.Text(
                          '${l10n.totalReceivable}: ${_formatCents(totalReceivable)} $cur')),
                  pw.Expanded(
                      child: pw.Text(
                          '${l10n.totalPayable}: ${_formatCents(totalPayable)} $cur')),
                ]),
                pw.SizedBox(height: 2),
                pw.Row(children: [
                  pw.Expanded(
                      child: pw.Text(
                          '${l10n.paymentsReceived}: ${_formatCents(paymentsReceived)} $cur',
                          style: const pw.TextStyle(fontSize: 12))),
                  pw.Expanded(
                      child: pw.Text(
                          '${l10n.paymentsSent}: ${_formatCents(paymentsSent)} $cur',
                          style: const pw.TextStyle(fontSize: 12))),
                ]),
                pw.SizedBox(height: 6),
                pw.Text(
                  netLabel,
                  style: pw.TextStyle(
                      fontSize: 13, fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          pw.Header(level: 1, child: pw.Text(l10n.statementActivity)),
          _buildContactLedgerTable(
            activeEntries,
            activePayments,
            l10n,
            displayCurrency,
          ),
        ],
      ),
    );

    return pdf.save();
  }

  /// One chronological running-balance ledger for a single contact, built from
  /// the shared [buildContactStatement] helper — the same source of truth the
  /// in-app contact screen uses, so the statement a customer receives matches
  /// what the trader sees on screen.
  pw.Widget _buildContactLedgerTable(
    List<Entry> entries,
    List<Payment> payments,
    AppLocalizations l10n,
    String displayCurrency,
  ) {
    final statement = buildContactStatement(
      entries: entries,
      payments: payments,
      displayCurrency: displayCurrency,
    );
    if (statement.isEmpty) return pw.Text(l10n.emptyEntries);

    final rows = statement.map((ev) {
      final isCredit = ev.kind == StatementEventKind.receivableEntry ||
          ev.kind == StatementEventKind.paymentSent;
      final note = ev.isEntry ? ev.entry!.note : ev.payment!.note;
      final noteSuffix =
          (note != null && note.trim().isNotEmpty) ? ' · ${note.trim()}' : '';
      return [
        _dateFmt.format(ev.date),
        '${_statementEventLabel(ev, l10n)}$noteSuffix',
        isCredit ? '' : _formatCents(ev.amount),
        isCredit ? _formatCents(ev.amount) : '',
        _formatCents(ev.runningBalance),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: [
        l10n.entryDate,
        l10n.descriptionLabel,
        l10n.debit,
        l10n.credit,
        '${l10n.balance} ($displayCurrency)',
      ],
      data: rows,
      border: null,
      headerStyle: pw.TextStyle(
          fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey900),
      headerHeight: 22,
      cellHeight: 18,
      cellStyle: const pw.TextStyle(fontSize: 8),
      oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerRight,
      },
      columnWidths: {
        0: const pw.FlexColumnWidth(1.4),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FlexColumnWidth(1.3),
        3: const pw.FlexColumnWidth(1.3),
        4: const pw.FlexColumnWidth(1.6),
      },
    );
  }

  String _statementEventLabel(StatementEvent ev, AppLocalizations l10n) {
    if (ev.isEntry) {
      return _entryTypeLabel(ev.entry!.entryType.name, l10n);
    }
    final p = ev.payment!;
    return '${_directionLabel(p.direction.name, l10n)} (${_methodLabel(p.method.name, l10n)})';
  }

  // ── PDF: account statement (bank-style, all contacts) ──────────────────────

  /// A professional, bank-statement-style PDF covering the whole account: a
  /// branded header, a reconciled summary block, and one chronological ledger
  /// of every entry and payment with a running TMT balance.
  Future<void> exportAccountStatementPdf({
    required List<Contact> contacts,
    required List<Entry> entries,
    required List<Payment> payments,
    required AppLocalizations l10n,
    String displayCurrency = 'TMT',
  }) async {
    final pdf = pw.Document(theme: await _pdfTheme());
    final contactById = {for (final c in contacts) c.id: c};
    final now = DateTime.now();
    // Display-currency snapshot, matching the in-app UI.
    int amt(int tmt, int usd) => displayCurrency == 'USD' ? usd : tmt;
    final cur = displayCurrency;

    final activeEntries = entries.where((e) => !e.isDeleted).toList();
    final activePayments = payments.where((p) => !p.isDeleted).toList();

    // Summary figures in display-currency cents.
    final totalReceivable = activeEntries
        .where((e) => e.entryType.name == 'receivable')
        .fold<int>(0, (s, e) => s + amt(e.amountTmt, e.amountUsd));
    final totalPayable = activeEntries
        .where((e) => e.entryType.name == 'payable')
        .fold<int>(0, (s, e) => s + amt(e.amountTmt, e.amountUsd));
    final paymentsReceived = activePayments
        .where((p) => p.direction.name == 'received')
        .fold<int>(0, (s, p) => s + amt(p.amountTmt, p.amountUsd));
    final paymentsSent = activePayments
        .where((p) => p.direction.name == 'sent')
        .fold<int>(0, (s, p) => s + amt(p.amountTmt, p.amountUsd));
    // Balance = net amount owed TO the user. Receivables and outbound payments
    // (which clear a payable) increase it; payables and inbound payments
    // (which clear a receivable) decrease it.
    final closing =
        totalReceivable - totalPayable - paymentsReceived + paymentsSent;

    // One chronological ledger of every transaction.
    final txns = <_StatementTxn>[];
    for (final e in activeEntries) {
      final name = contactById[e.contactId]?.name ?? e.contactId;
      final isReceivable = e.entryType.name == 'receivable';
      final value = amt(e.amountTmt, e.amountUsd);
      final note = (e.note != null && e.note!.trim().isNotEmpty)
          ? ' · ${e.note!.trim()}'
          : '';
      txns.add(_StatementTxn(
        date: e.entryDate,
        sortAt: e.createdAt,
        description: '$name — ${_entryTypeLabel(e.entryType.name, l10n)}$note',
        credit: isReceivable ? value : 0,
        debit: isReceivable ? 0 : value,
      ));
    }
    for (final p in activePayments) {
      final name = contactById[p.contactId]?.name ?? p.contactId;
      final isReceived = p.direction.name == 'received';
      final value = amt(p.amountTmt, p.amountUsd);
      final note = (p.note != null && p.note!.trim().isNotEmpty)
          ? ' · ${p.note!.trim()}'
          : '';
      txns.add(_StatementTxn(
        date: p.paymentDate,
        sortAt: p.createdAt,
        description:
            '$name — ${_directionLabel(p.direction.name, l10n)} (${_methodLabel(p.method.name, l10n)})$note',
        credit: isReceived ? 0 : value,
        debit: isReceived ? value : 0,
      ));
    }
    txns.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.sortAt.compareTo(b.sortAt);
    });

    var running = 0;
    final rows = txns.map((t) {
      running += t.credit - t.debit;
      return [
        _dateFmt.format(t.date),
        t.description,
        t.debit == 0 ? '' : _formatCents(t.debit),
        t.credit == 0 ? '' : _formatCents(t.credit),
        _formatCents(running),
      ];
    }).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        footer: (ctx) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            'Toý depderi · ${l10n.pageOf(ctx.pageNumber.toString(), ctx.pagesCount.toString())}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (ctx) => [
          _statementHeader(l10n, now),
          pw.SizedBox(height: 14),
          _statementSummary(
            l10n,
            totalReceivable: totalReceivable,
            totalPayable: totalPayable,
            paymentsReceived: paymentsReceived,
            paymentsSent: paymentsSent,
            closing: closing,
            currency: cur,
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            l10n.statementActivity.toUpperCase(),
            style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 0.5),
          ),
          pw.SizedBox(height: 6),
          if (rows.isEmpty)
            pw.Text(l10n.emptyEntries,
                style: const pw.TextStyle(color: PdfColors.grey600))
          else
            pw.TableHelper.fromTextArray(
              headers: [
                l10n.entryDate,
                l10n.descriptionLabel,
                l10n.debit,
                l10n.credit,
                '${l10n.balance} ($cur)',
              ],
              data: rows,
              border: null,
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                  color: PdfColors.white),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.blueGrey900),
              headerHeight: 22,
              cellHeight: 18,
              cellStyle: const pw.TextStyle(fontSize: 8),
              oddRowDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey100),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
              },
              columnWidths: {
                0: const pw.FlexColumnWidth(1.4),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(1.3),
                3: const pw.FlexColumnWidth(1.3),
                4: const pw.FlexColumnWidth(1.6),
              },
            ),
        ],
      ),
    );

    await _shareFile(
      data: await pdf.save(),
      filename: 'hasap_depderi_statement_${_dateFmt.format(now)}.pdf',
      mimeType: 'application/pdf',
    );
  }

  pw.Widget _statementHeader(AppLocalizations l10n, DateTime now) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Toý depderi',
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.Text(l10n.accountStatement,
                    style: const pw.TextStyle(
                        fontSize: 12, color: PdfColors.grey700)),
              ],
            ),
            pw.Text(l10n.statementDate(_dateFmt.format(now)),
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(color: PdfColors.grey400, thickness: 1),
      ],
    );
  }

  pw.Widget _statementSummary(
    AppLocalizations l10n, {
    required int totalReceivable,
    required int totalPayable,
    required int paymentsReceived,
    required int paymentsSent,
    required int closing,
    String currency = 'TMT',
  }) {
    pw.Widget line(String label, int cents,
        {bool bold = false, PdfColor? color}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label,
                style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight:
                        bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
            pw.Text('${_formatCents(cents)} $currency',
                style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight:
                        bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                    color: color)),
          ],
        ),
      );
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          line(l10n.openingBalance, 0),
          line(l10n.totalReceivable, totalReceivable),
          line(l10n.totalPayable, totalPayable),
          line(l10n.paymentsReceived, paymentsReceived),
          line(l10n.paymentsSent, paymentsSent),
          pw.Divider(color: PdfColors.grey400),
          line(l10n.closingBalance, closing,
              bold: true,
              color: closing >= 0 ? PdfColors.green800 : PdfColors.red800),
          pw.SizedBox(height: 4),
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(
              closing >= 0
                  ? l10n
                      .statementOwedToYou('${_formatCents(closing)} $currency')
                  : l10n.statementYouOwe(
                      '${_formatCents(closing.abs())} $currency'),
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  String _entryTypeLabel(String name, AppLocalizations l10n) =>
      name == 'receivable' ? l10n.receivable : l10n.payable;

  String _directionLabel(String name, AppLocalizations l10n) =>
      name == 'received' ? l10n.received : l10n.sent;

  String _methodLabel(String name, AppLocalizations l10n) => switch (name) {
        'cash' => l10n.cash,
        'bank' => l10n.bank,
        'mixed' => l10n.mixed,
        'goods' => l10n.methodGoods,
        'forgiven' => l10n.methodForgiven,
        _ => name,
      };

  // ── Excel: all entries ─────────────────────────────────────────────────────

  Future<void> exportEntriesExcel({
    required List<Contact> contacts,
    required List<Entry> entries,
    required List<Payment> payments,
    List<Expense>? expenses,
    List<ExpenseCategory>? expenseCategories,
    AppLocalizations? l10n,
  }) async {
    final excel = Excel.createExcel();

    // Remove default empty sheet
    excel.delete('Sheet1');

    _buildContactsSheet(excel, contacts);
    _buildEntriesSheet(excel, contacts, entries, l10n);
    _buildPaymentsSheet(excel, payments);
    _buildOpenBalancesSheet(excel, contacts, entries);
    if (expenses != null && expenseCategories != null && l10n != null) {
      _buildExpensesSheet(excel, expenses, expenseCategories, l10n);
    }

    final bytes = excel.save();
    if (bytes == null) return;

    await _shareFile(
      data: bytes,
      filename: 'hasap_depderi_export_${_dateFmt.format(DateTime.now())}.xlsx',
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  }

  void _buildContactsSheet(Excel excel, List<Contact> contacts) {
    final sheet = excel['Contacts'];
    final headers = ['ID', 'Name', 'Phone', 'Type', 'Favorite', 'Created'];
    for (var i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    for (var r = 0; r < contacts.length; r++) {
      final c = contacts[r];
      final row = [
        c.id,
        c.name,
        c.phone ?? '',
        c.type.name,
        c.isFavorite ? 'Yes' : 'No',
        _dateFmt.format(c.createdAt),
      ];
      for (var i = 0; i < row.length; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r + 1))
            .value = TextCellValue(row[i]);
      }
    }
  }

  void _buildEntriesSheet(
    Excel excel,
    List<Contact> contacts,
    List<Entry> entries,
    AppLocalizations? l10n,
  ) {
    final sheet = excel['Entries'];
    final headers = [
      'ID',
      'Contact',
      'Type',
      'Amount',
      'Currency',
      'Rate',
      'TMT',
      'USD',
      'Settlement',
      'Status',
      'Date',
      'Due'
    ];
    for (var i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    final contactById = {for (final c in contacts) c.id: c};
    final active = entries.where((e) => !e.isDeleted).toList();
    for (var r = 0; r < active.length; r++) {
      final e = active[r];
      final contactLabel = e.contactId == null
          ? (e.entryType.name == 'receivable'
              ? (l10n?.kassaKindSale ?? 'Walk-in sale')
              : (l10n?.kassaRowCashBuy ?? 'Walk-in purchase'))
          : (contactById[e.contactId]?.name ?? e.contactId!);
      final row = [
        e.id,
        contactLabel,
        e.entryType.name,
        _formatCents(e.amount),
        e.currency,
        e.rate.toString(),
        _formatCents(e.amountTmt),
        _formatCents(e.amountUsd),
        e.settlementType.name,
        e.status.name,
        _dateFmt.format(e.entryDate),
        e.dueDate != null ? _dateFmt.format(e.dueDate!) : '',
      ];
      for (var i = 0; i < row.length; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r + 1))
            .value = TextCellValue(row[i]);
      }
    }
  }

  void _buildPaymentsSheet(Excel excel, List<Payment> payments) {
    final sheet = excel['Payments'];
    final headers = [
      'ID',
      'Contact',
      'Direction',
      'Amount',
      'Currency',
      'Rate',
      'TMT',
      'USD',
      'Method',
      'Date'
    ];
    for (var i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    final active = payments.where((p) => !p.isDeleted).toList();
    for (var r = 0; r < active.length; r++) {
      final p = active[r];
      final row = [
        p.id,
        p.contactId,
        p.direction.name,
        _formatCents(p.amount),
        p.currency,
        p.rate.toString(),
        _formatCents(p.amountTmt),
        _formatCents(p.amountUsd),
        p.method.name,
        _dateFmt.format(p.paymentDate),
      ];
      for (var i = 0; i < row.length; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r + 1))
            .value = TextCellValue(row[i]);
      }
    }
  }

  void _buildOpenBalancesSheet(
      Excel excel, List<Contact> contacts, List<Entry> entries) {
    final sheet = excel['Open Balances'];
    final headers = ['Contact', 'Type', 'Amount', 'Currency', 'Status', 'Due'];
    for (var i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    final contactById = {for (final c in contacts) c.id: c};
    final open = entries
        .where((e) =>
            !e.isDeleted &&
            e.contactId != null &&
            (e.status.name == 'open' || e.status.name == 'partial'))
        .toList();
    for (var r = 0; r < open.length; r++) {
      final e = open[r];
      final contactName = contactById[e.contactId]?.name ?? e.contactId!;
      final row = [
        contactName,
        e.entryType.name,
        _formatCents(e.amount),
        e.currency,
        e.status.name,
        e.dueDate != null ? _dateFmt.format(e.dueDate!) : '',
      ];
      for (var i = 0; i < row.length; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r + 1))
            .value = TextCellValue(row[i]);
      }
    }
  }

  void _buildExpensesSheet(Excel excel, List<Expense> expenses,
      List<ExpenseCategory> expenseCategories, AppLocalizations l10n) {
    final sheet = excel['Expenses'];
    final categoryById = {for (final c in expenseCategories) c.id: c};
    final headers = [
      'ID',
      'Date',
      'Category',
      'Amount',
      'Currency',
      'Rate',
      'TMT',
      'USD',
      'Note'
    ];
    for (var i = 0; i < headers.length; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = TextCellValue(headers[i]);
    }
    final active = expenses.where((e) => !e.isDeleted).toList();
    for (var r = 0; r < active.length; r++) {
      final e = active[r];
      final category = categoryById[e.categoryId];
      final categoryLabel = category != null
          ? expenseCategoryLabel(category, l10n)
          : e.categoryId;
      final row = [
        e.id,
        _dateFmt.format(e.expenseDate),
        categoryLabel,
        _formatCents(e.amount),
        e.currency,
        e.rate.toString(),
        _formatCents(e.amountTmt),
        _formatCents(e.amountUsd),
        e.note ?? '',
      ];
      for (var i = 0; i < row.length; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: r + 1))
            .value = TextCellValue(row[i]);
      }
    }
  }

  // ── Shared helper ──────────────────────────────────────────────────────────

  Future<void> _shareFile({
    required List<int> data,
    required String filename,
    required String mimeType,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(data);
    await Share.shareXFiles([XFile(file.path, mimeType: mimeType)]);
  }

  static String _formatCents(int cents) {
    return _numFmt.format(cents.toDisplayAmount());
  }
}

/// One row in the account-statement ledger. [credit] increases the running
/// balance (owed to you), [debit] decreases it. Both are TMT cents.
class _StatementTxn {
  final DateTime date;
  final DateTime sortAt;
  final String description;
  final int credit;
  final int debit;

  const _StatementTxn({
    required this.date,
    required this.sortAt,
    required this.description,
    required this.credit,
    required this.debit,
  });
}

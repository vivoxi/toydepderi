import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/expenses/domain/expense_category.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';

/// A one-shot snapshot of every active (non-deleted) ledger record, used to
/// build the shareable Excel workbook and PDF account statement.
class LedgerExportData {
  final List<Contact> contacts;
  final List<Entry> entries;
  final List<Payment> payments;
  final List<Expense> expenses;
  final List<ExpenseCategory> expenseCategories;

  const LedgerExportData({
    required this.contacts,
    required this.entries,
    required this.payments,
    required this.expenses,
    required this.expenseCategories,
  });
}

/// Loads the current ledger state from the local database via the existing
/// DAO `watchAll` streams (each already maps rows to domain objects and skips
/// soft-deleted records). Shared by the dashboard share sheet and the reports
/// screen so the export data is gathered in exactly one place.
Future<LedgerExportData> loadLedgerExportData(WidgetRef ref) async {
  final contacts =
      await ref.read(contactsDaoProvider).watchAll(favoritesFirst: false).first;
  final entries = await ref.read(entriesDaoProvider).watchAll().first;
  final payments = await ref.read(paymentsDaoProvider).watchAll().first;
  final expenses = await ref.read(expensesDaoProvider).watchAll().first;
  final expenseCategories =
      await ref.read(expenseCategoriesDaoProvider).watchAll().first;

  return LedgerExportData(
    contacts: contacts,
    entries: entries,
    payments: payments,
    expenses: expenses,
    expenseCategories: expenseCategories,
  );
}

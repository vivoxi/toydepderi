import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/payments/data/payment_mapper.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

/// Feed filter. `transactions` covers both ledger entries (Algy/Bergi) and
/// payments (Amallar) — they were previously two separate, redundant-looking
/// chips, now merged into one. Expenses remain a distinct category.
enum TransactionFeedFilter { all, transactions, expenses }

final transactionFeedFilterProvider =
    StateProvider<TransactionFeedFilter>((_) => TransactionFeedFilter.all);

final transactionSearchQueryProvider = StateProvider<String>((_) => '');

final _allEntriesProvider = StreamProvider<List<Entry>>((ref) {
  return ref.watch(entriesDaoProvider).watchAll();
});

final _allPaymentsProvider = StreamProvider<List<Payment>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.payments)
        ..where((row) => row.isDeleted.equals(false))
        ..orderBy([
          (row) => OrderingTerm(
                expression: row.paymentDate,
                mode: OrderingMode.desc,
              ),
        ]))
      .watch()
      .map((rows) => rows.map(paymentRowToPayment).toList(growable: false));
});

final _allExpensesProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expensesDaoProvider).watchAll();
});

final _allContactsProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsDaoProvider).watchAll();
});

class TransactionListItem {
  final Entry? entry;
  final Payment? payment;
  final Expense? expense;
  final Contact? contact;

  const TransactionListItem.entry({
    required this.entry,
    required this.contact,
  })  : payment = null,
        expense = null;

  const TransactionListItem.payment({
    required this.payment,
    required this.contact,
  })  : entry = null,
        expense = null;

  const TransactionListItem.expense({
    required this.expense,
  })  : entry = null,
        payment = null,
        contact = null;

  bool get isEntry => entry != null;

  bool get isPayment => payment != null;

  bool get isExpense => expense != null;

  String? get contactId => entry != null ? entry!.contactId : payment?.contactId;

  String get id => entry?.id ?? payment?.id ?? expense!.id;

  DateTime get date => entry?.entryDate ?? payment?.paymentDate ?? expense!.expenseDate;

  bool get isOutgoing {
    if (entry != null) {
      return entry!.entryType == EntryType.payable;
    }
    if (payment != null) {
      return payment!.direction == PaymentDirection.sent;
    }
    // Expenses are always outgoing
    return true;
  }

  int amountFor(String displayCurrency) {
    if (entry != null) {
      return displayCurrency == 'USD' ? entry!.amountUsd : entry!.amountTmt;
    }
    if (payment != null) {
      return displayCurrency == 'USD' ? payment!.amountUsd : payment!.amountTmt;
    }
    return displayCurrency == 'USD' ? expense!.amountUsd : expense!.amountTmt;
  }

  String? get note => entry?.note ?? payment?.note ?? expense?.note;

  EntryStatus? get entryStatus => entry?.status;
}

final transactionFeedProvider = Provider<List<TransactionListItem>>((ref) {
  final entries = ref.watch(_allEntriesProvider).valueOrNull ?? const <Entry>[];
  final payments =
      ref.watch(_allPaymentsProvider).valueOrNull ?? const <Payment>[];
  final expenses =
      ref.watch(_allExpensesProvider).valueOrNull ?? const <Expense>[];
  final contacts =
      ref.watch(_allContactsProvider).valueOrNull ?? const <Contact>[];
  final filter = ref.watch(transactionFeedFilterProvider);
  final expensesEnabled =
      ref.watch(settingsProvider.select((s) => s.expensesEnabled));
  final query = ref.watch(transactionSearchQueryProvider).trim().toLowerCase();
  final contactById = {
    for (final contact in contacts) contact.id: contact,
  };

  final items = <TransactionListItem>[
    if (filter == TransactionFeedFilter.all ||
        filter == TransactionFeedFilter.transactions)
      ...entries.map(
        (entry) => TransactionListItem.entry(
          entry: entry,
          contact:
              entry.contactId == null ? null : contactById[entry.contactId],
        ),
      ),
    if (filter == TransactionFeedFilter.all ||
        filter == TransactionFeedFilter.transactions)
      ...payments.map(
        (payment) => TransactionListItem.payment(
          payment: payment,
          contact: contactById[payment.contactId],
        ),
      ),
    if (expensesEnabled &&
        (filter == TransactionFeedFilter.all ||
            filter == TransactionFeedFilter.expenses))
      ...expenses.map(
        (expense) => TransactionListItem.expense(
          expense: expense,
        ),
      ),
  ];

  items.sort((a, b) => b.date.compareTo(a.date));

  if (query.isEmpty) return items;

  return items.where((item) {
    final contactName = item.contact?.name.toLowerCase() ?? '';
    final note = (item.note ?? '').toLowerCase();
    return contactName.contains(query) || note.contains(query);
  }).toList();
});

String currentTransactionCurrency(Ref ref) {
  return ref.read(settingsProvider).displayCurrency;
}

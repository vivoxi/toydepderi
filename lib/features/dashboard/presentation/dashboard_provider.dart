import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/data/entries_repository.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

// ── Source streams ──────────────────────────────────────────────────────────

final _allEntriesProvider = StreamProvider<List<Entry>>((ref) {
  return ref.watch(entriesDaoProvider).watchAll();
});

final _thisMonthExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, 1);
  final to = DateTime(now.year, now.month, now.day, 23, 59, 59);
  return ref.watch(expensesDaoProvider).watchByDateRange(from, to);
});

class ContactBalanceItem {
  final Contact contact;
  final int receivable;
  final int payable;

  const ContactBalanceItem({
    required this.contact,
    required this.receivable,
    required this.payable,
  });

  int get totalExposure => receivable + payable;
}

// ── Aggregate providers ─────────────────────────────────────────────────────

/// Total receivable in the user's display currency.
final totalReceivableProvider = StreamProvider<int>((ref) {
  final settings = ref.watch(settingsProvider);
  return ref.watch(entriesDaoProvider).watchDashboardTotal(
        entryType: EntryType.receivable,
        displayCurrency: settings.displayCurrency,
      );
});

/// Total payable in the user's display currency.
final totalPayableProvider = StreamProvider<int>((ref) {
  final settings = ref.watch(settingsProvider);
  return ref.watch(entriesDaoProvider).watchDashboardTotal(
        entryType: EntryType.payable,
        displayCurrency: settings.displayCurrency,
      );
});

/// Total expenses for this month in the user's display currency.
final expensesThisMonthProvider = StreamProvider<int>((ref) async* {
  final expensesAsync = ref.watch(_thisMonthExpensesProvider);
  final settings = ref.watch(settingsProvider);

  await for (final expenses in expensesAsync.when(
    data: (data) => Stream.value(data),
    loading: () => const Stream.empty(),
    error: (err, st) => const Stream.empty(),
  )) {
    int total = 0;
    for (final expense in expenses) {
      if (!expense.isDeleted) {
        final amount = settings.displayCurrency == 'USD'
            ? expense.amountUsd
            : expense.amountTmt;
        total = total + (amount as int);
      }
    }
    yield total;
  }
});

/// Count of entries that are past their due date and not yet closed.
final overdueCountProvider = Provider<int>((ref) {
  final entriesAsync = ref.watch(_allEntriesProvider);
  final entries = entriesAsync.valueOrNull ?? [];
  final now = DateTime.now();

  return entries
      .where(
        (e) =>
            e.dueDate != null &&
            e.dueDate!.isBefore(now) &&
            e.status != EntryStatus.closed,
      )
      .length;
});

/// Favorite contacts, ordered favorites-first from the contacts stream.
final favoriteContactsProvider = Provider<List<Contact>>((ref) {
  final contactsAsync = ref.watch(allContactsStreamProvider);
  final contacts = contactsAsync.valueOrNull ?? [];
  return contacts.where((c) => c.isFavorite).toList();
});

/// All contacts stream (reuse or re-declare here for dashboard isolation).
final allContactsStreamProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsDaoProvider).watchAll();
});

final _contactBalanceTotalsProvider =
    StreamProvider<List<ContactBalanceTotals>>((ref) {
  final settings = ref.watch(settingsProvider);
  return ref
      .watch(entriesDaoProvider)
      .watchContactBalanceTotals(settings.displayCurrency);
});

final contactBalanceItemsProvider = Provider<List<ContactBalanceItem>>((ref) {
  final contacts = ref.watch(allContactsStreamProvider).valueOrNull ?? const [];
  final totals = ref.watch(_contactBalanceTotalsProvider).valueOrNull ??
      const <ContactBalanceTotals>[];
  final totalsByContact = {
    for (final total in totals) total.contactId: total,
  };

  final items = contacts
      .map(
        (contact) {
          final total = totalsByContact[contact.id];
          return ContactBalanceItem(
            contact: contact,
            receivable: total?.receivable ?? 0,
            payable: total?.payable ?? 0,
          );
        },
      )
      .where((item) => item.totalExposure > 0)
      .toList(growable: false);

  items.sort((a, b) {
    final byExposure = b.totalExposure.compareTo(a.totalExposure);
    if (byExposure != 0) {
      return byExposure;
    }
    return a.contact.name.toLowerCase().compareTo(b.contact.name.toLowerCase());
  });

  return items;
});

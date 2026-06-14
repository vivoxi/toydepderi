import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/presentation/entries_provider.dart';
import 'package:toy_depderi/features/payments/domain/credit_balance.dart';
import 'package:toy_depderi/features/payments/presentation/payment_balance_utils.dart';
import 'package:toy_depderi/features/payments/presentation/payments_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

// ── Contact streams ─────────────────────────────────────────────────────────

/// Stream of all non-deleted contacts (favorites first).
final allContactsWatchProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsDaoProvider).watchAll();
});

/// Single contact by ID.
final contactByIdProvider = StreamProvider.family<Contact?, String>((ref, id) {
  return ref.watch(contactsDaoProvider).watchById(id);
});

/// Open credit balances for a contact.
final contactOpenCreditsProvider =
    StreamProvider.family<List<CreditBalance>, String>((ref, contactId) {
  return ref.watch(creditBalancesDaoProvider).watchOpenByContact(contactId);
});

// ── Per-contact aggregates ──────────────────────────────────────────────────

/// Total receivable for a specific contact in the display currency.
final contactTotalReceivableProvider =
    Provider.family<int, String>((ref, contactId) {
  final entriesAsync = ref.watch(entriesByContactProvider(contactId));
  final allocationRows =
      ref.watch(paymentAllocationRowsProvider).valueOrNull ?? const [];
  final credits =
      ref.watch(contactOpenCreditsProvider(contactId)).valueOrNull ??
          const <CreditBalance>[];
  final payments =
      ref.watch(paymentsByContactProvider(contactId)).valueOrNull ?? const [];
  final settings = ref.watch(settingsProvider);
  final entries = entriesAsync.valueOrNull ?? [];
  final allocationTotals = buildAllocationTotalsByEntryFromRows(allocationRows);
  final paymentDirectionBySourcePaymentId = {
    for (final payment in payments) payment.id: payment.direction,
  };
  final outstandingEntries = entries
      .map(
        (entry) => resolveOutstandingEntry(
          entry,
          allocationTotals[entry.id] ?? EntryAllocationTotals.zero,
        ),
      )
      .toList(growable: false);
  final creditBreakdown = summarizeCreditBalances(
    credits: credits,
    paymentDirectionBySourcePaymentId: paymentDirectionBySourcePaymentId,
    displayCurrency: settings.displayCurrency,
  );

  return outstandingEntries
          .where(
            (e) =>
                e.entryType == EntryType.receivable &&
                (e.status == EntryStatus.open ||
                    e.status == EntryStatus.partial),
          )
          .fold(
            0,
            (sum, e) =>
                sum + amountInDisplayCurrency(e, settings.displayCurrency),
          ) +
      creditBreakdown.receivable;
});

/// Total payable for a specific contact in the display currency.
final contactTotalPayableProvider =
    Provider.family<int, String>((ref, contactId) {
  final entriesAsync = ref.watch(entriesByContactProvider(contactId));
  final allocationRows =
      ref.watch(paymentAllocationRowsProvider).valueOrNull ?? const [];
  final credits =
      ref.watch(contactOpenCreditsProvider(contactId)).valueOrNull ??
          const <CreditBalance>[];
  final payments =
      ref.watch(paymentsByContactProvider(contactId)).valueOrNull ?? const [];
  final settings = ref.watch(settingsProvider);
  final entries = entriesAsync.valueOrNull ?? [];
  final allocationTotals = buildAllocationTotalsByEntryFromRows(allocationRows);
  final paymentDirectionBySourcePaymentId = {
    for (final payment in payments) payment.id: payment.direction,
  };
  final outstandingEntries = entries
      .map(
        (entry) => resolveOutstandingEntry(
          entry,
          allocationTotals[entry.id] ?? EntryAllocationTotals.zero,
        ),
      )
      .toList(growable: false);

  final creditBreakdown = summarizeCreditBalances(
    credits: credits,
    paymentDirectionBySourcePaymentId: paymentDirectionBySourcePaymentId,
    displayCurrency: settings.displayCurrency,
  );

  return outstandingEntries
          .where(
            (e) =>
                e.entryType == EntryType.payable &&
                (e.status == EntryStatus.open ||
                    e.status == EntryStatus.partial),
          )
          .fold(
            0,
            (sum, e) =>
                sum + amountInDisplayCurrency(e, settings.displayCurrency),
          ) +
      creditBreakdown.payable;
});

/// Overdue entries for a contact (past dueDate AND not closed).
final contactOverdueEntriesProvider =
    Provider.family<List<Entry>, String>((ref, contactId) {
  final entriesAsync = ref.watch(entriesByContactProvider(contactId));
  final entries = entriesAsync.valueOrNull ?? [];
  final now = DateTime.now();

  return entries
      .where(
        (e) =>
            e.dueDate != null &&
            e.dueDate!.isBefore(now) &&
            e.status != EntryStatus.closed,
      )
      .toList();
});

// ── Save notifier ───────────────────────────────────────────────────────────

class ContactSaveNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> save(Contact contact) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(contactsDaoProvider).upsert(contact),
    );
  }

  Future<void> softDelete(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(contactsDaoProvider).softDelete(id),
    );
  }

  Future<void> restore(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(contactsDaoProvider).restore(id),
    );
  }
}

final contactSaveProvider =
    AsyncNotifierProvider<ContactSaveNotifier, void>(ContactSaveNotifier.new);

// ── Filter state ─────────────────────────────────────────────────────────────

enum ContactFilter { all, customer, supplier }

final contactFilterProvider =
    StateProvider<ContactFilter>((_) => ContactFilter.all);

final contactSearchQueryProvider = StateProvider<String>((_) => '');

/// Filtered + searched contacts list for the contacts list screen.
final filteredContactsProvider = Provider<List<Contact>>((ref) {
  final contacts = ref.watch(allContactsWatchProvider).valueOrNull ?? [];
  final filter = ref.watch(contactFilterProvider);
  final query = ref.watch(contactSearchQueryProvider).toLowerCase().trim();

  var filtered = contacts;

  if (filter == ContactFilter.customer) {
    filtered = filtered
        .where(
          (c) => c.type == ContactType.customer || c.type == ContactType.both,
        )
        .toList();
  } else if (filter == ContactFilter.supplier) {
    filtered = filtered
        .where(
          (c) => c.type == ContactType.supplier || c.type == ContactType.both,
        )
        .toList();
  }

  if (query.isNotEmpty) {
    filtered = filtered
        .where(
          (c) =>
              c.name.toLowerCase().contains(query) ||
              (c.phone?.contains(query) ?? false),
        )
        .toList();
  }

  return filtered;
});

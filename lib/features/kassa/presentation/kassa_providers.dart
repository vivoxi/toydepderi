import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/kassa/data/kassa_dao.dart';
import 'package:toy_depderi/features/kassa/domain/kassa_ledger.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

final kassaDaoProvider = Provider<KassaDao>((ref) {
  return KassaDao(ref.watch(appDatabaseProvider));
});

/// All payments across all contacts (kassa is account-wide, not per-contact).
final _allPaymentsProvider = StreamProvider<List<Payment>>((ref) {
  return ref.watch(paymentsDaoProvider).watchAll();
});

final _allEntriesProvider = StreamProvider<List<Entry>>((ref) {
  return ref.watch(entriesDaoProvider).watchAll();
});

final _allExpensesProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expensesDaoProvider).watchAll();
});

final cashAdjustmentsProvider = StreamProvider<List<CashAdjustmentRow>>((ref) {
  return ref.watch(kassaDaoProvider).watchActive();
});

/// Contact id → display name, so kassa rows derived from entries/payments can
/// show who the cash moved with.
final _contactNamesProvider = Provider<Map<String, String>>((ref) {
  final contacts =
      ref.watch(_allContactsForKassaProvider).valueOrNull ?? const <Contact>[];
  return {for (final c in contacts) c.id: c.name};
});

final _allContactsForKassaProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsDaoProvider).watchAll();
});

/// Period filter for the kassa screen.
enum KassaPeriod { today, week, month, all }

final kassaPeriodProvider =
    StateProvider<KassaPeriod>((ref) => KassaPeriod.all);

({DateTime? from, DateTime? to}) _rangeFor(KassaPeriod period, DateTime now) {
  final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
  switch (period) {
    case KassaPeriod.today:
      return (from: DateTime(now.year, now.month, now.day), to: endOfToday);
    case KassaPeriod.week:
      final start = now.subtract(Duration(days: now.weekday - 1));
      return (
        from: DateTime(start.year, start.month, start.day),
        to: endOfToday
      );
    case KassaPeriod.month:
      return (from: DateTime(now.year, now.month), to: endOfToday);
    case KassaPeriod.all:
      return (from: null, to: null);
  }
}

/// The derived cash book for the selected period. While the underlying streams
/// load, this reports an empty ledger seeded with the opening balance, matching
/// the codebase pattern of reading `valueOrNull` for derived views.
final kassaLedgerProvider = Provider<KassaLedger>((ref) {
  final settings = ref.watch(settingsProvider);
  final entries = ref.watch(_allEntriesProvider).valueOrNull ?? const <Entry>[];
  final payments =
      ref.watch(_allPaymentsProvider).valueOrNull ?? const <Payment>[];
  final expenses =
      ref.watch(_allExpensesProvider).valueOrNull ?? const <Expense>[];
  final adjustments = ref.watch(cashAdjustmentsProvider).valueOrNull ??
      const <CashAdjustmentRow>[];
  final period = ref.watch(kassaPeriodProvider);
  final range = _rangeFor(period, DateTime.now());

  return buildKassaLedger(
    openingCashTmt: settings.openingCashTmt,
    entries: entries,
    payments: payments,
    expenses: expenses,
    adjustments: adjustments,
    contactNames: ref.watch(_contactNamesProvider),
    from: range.from,
    to: range.to,
  );
});

/// Today's cash balance for the dashboard card (whole-history balance, not a
/// period-restricted view — the card is a "how much cash do I have right now"
/// glance).
final kassaTodayBalanceProvider = Provider<int>((ref) {
  final settings = ref.watch(settingsProvider);
  final entries = ref.watch(_allEntriesProvider).valueOrNull ?? const <Entry>[];
  final payments =
      ref.watch(_allPaymentsProvider).valueOrNull ?? const <Payment>[];
  final expenses =
      ref.watch(_allExpensesProvider).valueOrNull ?? const <Expense>[];
  final adjustments = ref.watch(cashAdjustmentsProvider).valueOrNull ??
      const <CashAdjustmentRow>[];
  return buildKassaLedger(
    openingCashTmt: settings.openingCashTmt,
    entries: entries,
    payments: payments,
    expenses: expenses,
    adjustments: adjustments,
  ).closingBalanceTmt;
});

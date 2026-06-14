import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/entitlements/debug_plan_override.dart';
import 'package:toy_depderi/core/entitlements/entitlement_engine.dart';
import 'package:toy_depderi/core/entitlements/free_limits.dart';
import 'package:toy_depderi/core/entitlements/plan.dart';
import 'package:toy_depderi/features/kassa/presentation/kassa_providers.dart';
import 'package:toy_depderi/features/license/presentation/license_provider.dart';

// ── Trial state (Phase 3 wiring) ────────────────────────────────────────────

typedef TrialState = ({Plan plan, DateTime expiresAt});

/// Trial state, wired by entitlementBootstrapProvider at startup.
/// On lapse: verifyOffline() returns null on next launch, trialStateProvider stays null.
/// Data remains intact and viewable, user reverts to Free automatically.
final trialStateProvider = StateProvider<TrialState?>((ref) => null);

// ── Grandfathering state (Phase 3.5 bootstrap) ─────────────────────────────

/// Set during first-launch bootstrap if device was using Hasap Depderi
/// before monetization was introduced.
final grandfatheredProvider = StateProvider<bool>((ref) => false);

// ── Count providers ────────────────────────────────────────────────────────

/// Count of non-deleted contacts.
final contactsCountProvider = StreamProvider<int>((ref) {
  final contacts = ref.watch(contactsDaoProvider).watchAll();
  return contacts.map((list) => list.length);
});

/// Count of non-deleted ledger entries.
final entriesCountProvider = StreamProvider<int>((ref) {
  final entries = ref.watch(entriesDaoProvider).watchAll();
  return entries.map((list) => list.length);
});

/// Count of non-deleted payments.
final paymentsCountProvider = StreamProvider<int>((ref) {
  return ref.watch(paymentsDaoProvider).watchActiveCount();
});

/// Combined count of ledger entries + payments.
final ledgerRecordCountProvider = Provider<int>((ref) {
  final entriesCount = ref.watch(entriesCountProvider).valueOrNull ?? 0;
  final paymentsCount = ref.watch(paymentsCountProvider).valueOrNull ?? 0;
  return entriesCount + paymentsCount;
});

/// Count of non-deleted expenses created in the current calendar month.
final expensesThisMonthCountProvider = StreamProvider<int>((ref) {
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  // End of month: first instant of next month, minus 1ms
  final endOfMonth = DateTime(now.year, now.month + 1, 1)
      .subtract(const Duration(milliseconds: 1));
  final expenses = ref.watch(expensesDaoProvider).watchByDateRange(
        startOfMonth,
        endOfMonth,
      );
  return expenses.map((list) => list.length);
});

/// Count of all non-deleted expenses (not month-scoped), for the combined cap.
final expensesCountProvider = StreamProvider<int>((ref) {
  final expenses = ref.watch(expensesDaoProvider).watchAll();
  return expenses.map((list) => list.length);
});

/// Count of non-deleted manual kassa cash adjustments.
final cashAdjustmentsCountProvider = Provider<int>((ref) {
  return ref.watch(cashAdjustmentsProvider).valueOrNull?.length ?? 0;
});

/// Combined transaction count the Free cap applies to: ledger entries +
/// payments + expenses + manual kassa cash adjustments (all current,
/// non-deleted). Contacts are NOT included — they are uncapped.
final transactionCountProvider = Provider<int>((ref) {
  final entries = ref.watch(entriesCountProvider).valueOrNull ?? 0;
  final payments = ref.watch(paymentsCountProvider).valueOrNull ?? 0;
  final expenses = ref.watch(expensesCountProvider).valueOrNull ?? 0;
  final cashAdjustments = ref.watch(cashAdjustmentsCountProvider);
  return entries + payments + expenses + cashAdjustments;
});

// ── Entitlement resolution ──────────────────────────────────────────────────

/// The resolved entitlement for the current device, accounting for
/// license, trial, grandfathering, and debug overrides.
final entitlementProvider = Provider<Entitlement>((ref) {
  final license = ref.watch(licenseProvider);
  final trialState = ref.watch(trialStateProvider);
  final grandfathered = ref.watch(grandfatheredProvider);

  final resolved = resolveEntitlement(
    license: license,
    trialPlan: trialState?.plan,
    trialExpiresAt: trialState?.expiresAt,
    grandfathered: grandfathered,
  );

  // Apply debug override (dev builds only; release builds never override)
  return applyDebugPlanOverride(
    resolved,
    define: const String.fromEnvironment('DEBUG_PLAN'),
  );
});

// ── Cap providers (gates) ──────────────────────────────────────────────────

/// True iff the user can add a new transaction — ledger entry, payment,
/// expense, or kassa cash adjustment — under the combined Free cap. Pro, trial,
/// and grandfathered users are uncapped.
final canAddTransactionProvider = Provider<bool>((ref) {
  final entitlement = ref.watch(entitlementProvider);
  if (!entitlement.capsApply) {
    return true; // Pro, trial, or grandfathered
  }
  return ref.watch(transactionCountProvider) < kFreeMaxTransactions;
});

/// Contacts are uncapped — a contact with no transactions costs nothing, and
/// capping the core graph throttles the habit we want to build.
final canAddContactProvider = Provider<bool>((ref) => true);

/// Ledger records (entries + payments) share the combined transaction cap.
final canAddLedgerRecordProvider =
    Provider<bool>((ref) => ref.watch(canAddTransactionProvider));

/// Expenses share the combined transaction cap.
final canAddExpenseProvider =
    Provider<bool>((ref) => ref.watch(canAddTransactionProvider));

/// Kassa (the cash book) is free for everyone — it is half the app's
/// "debt tracker + cash ledger" identity, so it is never gated.
final canUseKassaProvider = Provider<bool>((ref) => true);

/// Notes — the capture inbox (voice, Smart Add, text, photo) — is Pro-only.
/// Free users see the Notes tab locked with an upgrade prompt.
final canUseNotesProvider = Provider<bool>((ref) {
  return ref.watch(entitlementProvider).can(ProFeature.notes);
});

/// True iff the user can use AI-assisted capture insertion.
final canUseAutoInsertProvider = Provider<bool>((ref) {
  final entitlement = ref.watch(entitlementProvider);
  return entitlement.can(ProFeature.autoInsert);
});

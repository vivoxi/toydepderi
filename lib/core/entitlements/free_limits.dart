/// Free-tier usage cap (ROADMAP §5.2).
///
/// RULE: start tight, loosen later, NEVER tighten — loosening delights users,
/// tightening enrages them. Over the cap the user can always VIEW all existing
/// data; only ADDING new records is blocked. Data is never deleted.
///
/// A single combined budget across every user-created transaction: ledger
/// entries + payments + expenses + manual kassa cash adjustments. Counted as
/// CURRENT non-deleted records, so deleting or closing records frees space.
/// Contacts are intentionally NOT capped — a contact with no transactions
/// costs nothing, and capping the core graph throttles the habit we want.
const int kFreeMaxTransactions = 300;

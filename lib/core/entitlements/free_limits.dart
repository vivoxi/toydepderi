/// Free-tier usage cap.
///
/// RULE: start tight, loosen later, NEVER tighten — loosening delights users,
/// tightening enrages them. Over the cap the user can always VIEW all existing
/// data; only ADDING new records is blocked. Data is never deleted.
///
/// PLACEHOLDER: this value and what it counts are inherited scaffolding and
/// are NOT wired to any Toý gate yet. Toý's Free tier must be sized for its
/// own domain — one toý can produce hundreds of gifts in a single evening of
/// batch entry, so a per-record cap that made sense for a daily trader ledger
/// would be wrong here. See docs/toy-depderi-improvement-plan.md ("Monetization
/// rethink") before gating anything on this constant. People are intentionally
/// never capped — capping the social graph throttles the habit we want.
const int kFreeMaxTransactions = 300;

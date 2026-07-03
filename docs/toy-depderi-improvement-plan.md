# Toý depderi — bugs & improvement plan

_Compiled 2026-07-03 from a full-code review on `claude/toy-depderi-review-giw2fp`.
The de-fork sweep (dead hasap-depderi settings columns, ~440 dead l10n keys,
dead widgets, splash tagline) landed together with this document; everything
below is **still open**._

Verified against Flutter 3.44.4 stable / Dart 3.12; full suite green
(`flutter test`, 188 tests) at time of writing.

Priorities: **P0** = data corruption or money-wrong, fix before any release.
**P1** = correctness/UX bugs users will hit. **P2** = hardening and polish.
**P3** = product-level decisions.

---

## P0 — money correctness

### 1. "5,000" is recorded as 5 manat in batch gift entry

- **Where:** `lib/features/gifts/presentation/batch_gift_screen.dart:54`
  (`_parseCash`) and `:302` (input formatter), shared root cause with
  `lib/core/utils/money.dart:25` (`parseMoneyToCents`).
- **Problem:** the cash field allows commas
  (`FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))`), and the parser
  does `replaceAll(',', '.')` — a comma is always treated as a *decimal*
  separator. But the app itself displays money with comma *thousands*
  separators (`formatMoney` → "5,000 manat"), so users will naturally type
  them. `"5,000"` → `"5.000"` → **5.00 manat instead of 5 000**. A wedding
  ledger that silently records 1/1000 of a gift is the worst bug this app
  can have.
- **Fix:**
  1. Use the existing `DecimalTextInputFormatter` (digits + one dot, capped
     decimals) on the batch cash field, like every other money field. That
     alone closes the typing path.
  2. Harden the parsers anyway (paste path): in `parseMoneyToCents` /
     `tryParseMoneyToCents`, treat `,` as a decimal separator **only when
     there is no `.` present and at most one comma**; otherwise strip commas
     as grouping. Reject strings with multiple separators.
- **Tests:** `"5,000"` → 500000¢ (grouping), `"5,50"` → 550¢ (decimal),
  `"1,234.56"` → 123456¢, `"1.2.3"` → null.

### 2. Malformed cash silently saves as 0

- **Where:** `batch_gift_screen.dart:56` — `((double.tryParse(raw) ?? 0) * 100)`.
- **Problem:** any unparseable non-empty amount commits the gift with zero
  cash, with no feedback. Combined with bug 1, `"1,000.50"` currently saves
  a **0-manat** gift.
- **Fix:** make `_parseCash` return `int?`; on `null` (non-empty but invalid)
  block the save and show an inline field error instead of committing.
- **Tests:** widget test — invalid amount + save leaves session list empty
  and shows the error; empty amount still saves as a valid 0-cash gift
  (items-only gifts are legitimate).

### 3. Gift commit is not atomic

- **Where:** `lib/features/gifts/presentation/batch_gift_controller.dart:96`
  (`commit`: `addPerson` then `addGift`) and
  `lib/features/gifts/data/gift_dao.dart:79` (`addGift`: gift insert + item
  inserts in a loop).
- **Problem:** a failure between statements strands an auto-created person
  with no gift, or a gift missing some of its items. Batch entry is used
  live at the event — interruptions will happen.
- **Fix:** wrap the body of `GiftDao.addGift` in `_db.transaction(...)`;
  add a `GiftDao.addGiftForNewPerson(...)` (or pass a `Transaction`-scoped
  callback) so person + gift creation from batch commit share one
  transaction too.
- **Tests:** DAO test that a failing item insert (e.g. duplicate PK) rolls
  back the gift row.

---

## P1 — correctness / UX bugs

### 4. License device binding is a no-op in the stored-hash path

- **Where:** `lib/core/services/license_service.dart:59` —
  `verifyOfflineFromTokenWithStoredHash` calls
  `verifyOfflineFromToken(token, deviceId: token.deviceId)`, i.e. it compares
  the token's device id **against itself**. The check can never fail.
- **Impact:** none *today* (production wires `LicenseServiceMock`), but this
  is precisely the function the real offline-JWT path will use, and the
  existing test (`test/core/license_service_test.dart:107`) only exercises
  the tamper branch, so nothing will catch it later.
- **Fix:** add a required `deviceId` parameter and pass the *actual* device
  id from the caller. Add a test: valid hash + wrong device →
  `LicenseDeviceMismatchException`.

### 5. Batch tally mixes received and given money

- **Where:** `batch_gift_controller.dart:87` (`setDirection`) +
  `BatchGiftState.totalsByCurrency`.
- **Problem:** toggling direction mid-session keeps previous entries in the
  same session list, so the gold tally can sum *received* and *given*
  amounts into one number.
- **Fix (pick one):** (a) keep totals per direction and show only the active
  direction's total, or (b) clear the session list on direction change
  (entries are already persisted; the list is display-only). (a) preserves
  the undo affordance and is preferred.

### 6. Bulk guest import doesn't dedupe against existing people

- **Where:** `lib/features/guests/data/guest_dao.dart:48` (`addPeople`).
- **Problem:** dedupes case-insensitively *within* the pasted batch only.
  Importing a list that overlaps existing people creates duplicates — the
  exact situation `likelyDuplicate` exists to prevent in single-add.
- **Fix:** load existing names for the household (already indexed by
  `idx_people_household`), skip case-insensitive matches, return
  `(inserted, skipped)` so the UI can report "12 added, 3 already existed".

### 7. Item-suggestion chips include undone gifts and read the whole table

- **Where:** `lib/features/gifts/data/gift_dao.dart:132` (`recentItemTypes`).
- **Problem:** loads every `gift_items` row into memory, and items whose
  parent gift was soft-deleted (batch undo) still surface as "recently used".
- **Fix:** join `gifts` with `is_deleted = 0`, `ORDER BY created_at DESC
  LIMIT ~200`, then Dart-side distinct as now.

### 8. Batch session cards round money to one decimal

- **Where:** `batch_gift_screen.dart:748` — `_money` shows 10.55 as "10.6".
- **Fix:** delete `_money` and use `formatMoney` / `centsToInputText` from
  `core/utils/money.dart`. One formatter, one behavior.

### 9. Custom-item dialog has no cancel action

- **Where:** `batch_gift_screen.dart:825` (`_addCustomItem`) — only "OK";
  dismissal is barrier-tap only. Add an explicit cancel TextButton and
  localize the dialog ("Zat", hint) while there (see §10).

---

## P2 — hardening & consistency

### 10. Hardcoded Turkmen strings bypass l10n (~38 sites)

- **Where (worst first):** `app_router.dart:144-163` (nav labels),
  `sowgatlar_screen.dart` ("Sowgat goş", "Adam gözle…", "Entek sowgat ýok."),
  `myhmanlar_screen.dart` (10 sites), `byujet_screen.dart` (8),
  `tasks_screen.dart` (5), `batch_gift_screen.dart` ("Adyny ýaz…", "Zat",
  "serwiz, çäýnek…"), `add_loan_sheet.dart`, `add_expense_sheet.dart`,
  `people_screen.dart`, `basga_screen.dart`.
- **Problem:** the app ships a full Russian translation, but Russian users
  get mixed-language UI on every main tab.
- **Fix:** mechanical sweep — add keys to both `.arb` files, replace
  literals, `flutter gen-l10n`. Consider turning on a lint or a simple CI
  grep (`Text('` with Turkmen characters) to stop regressions.

### 11. PIN hashing is single-round SHA-256

- **Where:** `lib/features/auth/data/pin_repository.dart:25`.
- **Problem:** a 4–6 digit PIN hashed with one SHA-256 round is
  brute-forceable in milliseconds if secure storage ever leaks. Low severity
  for an offline family app, but the fix is cheap.
- **Fix:** PBKDF2-HMAC-SHA256 (~100k iterations) via `package:cryptography`,
  or at minimum an iterated hash. Version the stored record
  (`{v: 2, salt, hash}`) and lazily re-hash v1 records on next successful
  verify. Keep the existing lockout logic (it's good).

### 12. Backup / PIN restore semantics — document the decision

- Restoring a backup with `pin_enabled: true` onto a fresh device leaves the
  app **unlocked** (no PIN exists in secure storage; `PinNotifier` treats
  that as authenticated). That is a *reasonable* choice — better than locking
  the user out of their own restored data — but it should be an explicit,
  commented decision in `pin_provider.dart`, and the settings screen should
  prompt to set a new PIN when `pinEnabled && !hasPin`.

### 13. No CI

- The repo has no workflow running `flutter analyze` + `flutter test`.
  Given the test suite already exists and runs in ~20s, a minimal GitHub
  Actions workflow (setup-flutter, pub get, analyze, test) pays for itself
  immediately. Gate on zero analyzer errors; the current tree is clean apart
  from one pre-existing `onReorder` deprecation info in `toy_screen.dart:106`
  (fix by moving to `onReorderItem` while touching that file).

### 14. Rename the `hsp_*` widget prefix

- `hsp_avatar`, `hsp_icon_box`, `hsp_segmented` (+ `pressable_scale`) are the
  surviving shared widgets; "hsp" is hasap's initialism. Cosmetic, but the
  de-fork isn't done while the design system is named after the old app.
  Suggest `td_*` or plain names (`AppAvatar`, `IconBox`, `Segmented`).

### 15. Batch entry misc polish

- `_saveButton` has no visual disabled/pressed state while `_saving`.
- Picking a person suggestion sets `_nameCtrl.text` without moving the
  cursor to the end.
- `commit()` uses the typed name for the session card even when a
  `personId` was picked; if the user picks a suggestion after editing the
  text the card can show a name that doesn't match the persisted person.
  Pass the resolved person's `fullName` back instead.

---

## P3 — product decisions (the real "plan from scratch" area)

### 16. Monetization: size the Free tier for the toý domain

The entitlement engine (license → trial → grandfathered → free) is sound and
worth keeping. What must be re-planned is *what Free means*:

- `kFreeMaxTransactions = 300` was calibrated for a trader adding a handful
  of entries per day. A toý produces **hundreds of gifts in one evening** —
  a batch-entry session would slam into a per-record cap at the exact moment
  of highest emotional stakes. Never gate mid-batch.
- Options that fit the domain better (pick during planning, not in code):
  1. **Free = one full toý**, Pro unlocks the multi-toý archive (the schema
     already anticipates this — `Toys` is a table, not a singleton).
  2. **Free = core ledger, Pro = outputs** (PDF/Excel statements, printed
     gift book) — the `pdf`/`excel`/`printing` deps are already in pubspec
     and unused so far.
  3. **Free = everything during the toý, Pro = keep-forever** (archive
     access after N months).
- Decide the trial story (the seeded "first toý free" *is* a trial), then:
  fix §4, wire `verifySignedLicenseToken` (the RSA JWT path and
  `keys/license_public.pem` already exist), replace `LicenseServiceMock`,
  and define the activation UX around the existing code+phone flow.

### 17. Loans: currency on payments

`LoanPayments` has no currency column — payments implicitly share the loan's
currency. Fine for v1, but the moment a USD loan gets a TMT repayment the
balance is wrong with no way to express it. Either enforce (reject mismatched
entry UI) or add `currency` + conversion-free per-currency balances, matching
the gifts approach ("no conversion, tag only").

### 18. Backup: from "share a JSON" to a habit

`lastBackupAt`/`lastBackupLocation` columns exist but nothing writes them.
Planned loop: write them on successful export → surface "last backup N days
ago" on the home screen (loud when stale or never) → nudge after high-volume
sessions (e.g. a batch session that added 50+ gifts). Also bump-check:
`importJson` currently accepts backups with a *missing* checksum
(`checksum != null` guard) — keep for hand-edited recovery, but surface a
"checksum absent" warning in the preview so silent corruption is visible.

### 19. Migration testing infrastructure

Schema v3 added a hand-rolled migration test (raw v2 DDL + `PRAGMA
user_version`). That works but won't scale past a few versions. Adopt drift's
`make-migrations` / `schema_test` tooling (exported schema snapshots per
version, generated step-by-step migration tests) before v4.

---

## Suggested order of attack

| Step | Items | Size |
|------|-------|------|
| 1 | §1, §2 (money parsing + validation, shared parser tests) | small |
| 2 | §3 (transactions), §7 (recent items query) | small |
| 3 | §5, §8, §9, §15 (batch polish batch) | small |
| 4 | §10 (i18n sweep) + §13 (CI to lock it in) | medium |
| 5 | §6 (bulk dedupe), §12 (restore-PIN prompt) | small |
| 6 | §16 decision spike → §4 + real license service | medium/large |
| 7 | §11 (PIN KDF), §14 (rename), §17–19 as scheduled | medium |

Steps 1–3 are a single focused PR; nothing in them changes schema or UX
structure, so they're safe to ship immediately.

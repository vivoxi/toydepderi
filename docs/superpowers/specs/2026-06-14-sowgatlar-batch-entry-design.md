# Sowgatlar batch gift entry — design

**Date:** 2026-06-14
**Status:** Approved (brainstorm), pending implementation plan
**Make-or-break #2** — the post-wedding retention core.

## Problem

After a toý, the host sits down with a stack of envelopes / a written list and
logs gift after gift. Today's `AddGiftSheet` is a one-at-a-time modal: every
gift means re-opening the sheet, re-picking direction, re-entering context. That
friction kills the exact moment the app most needs to win. We need a fast
**sequential** flow: log a gift → it's saved → immediately start the next, never
re-opening a form.

## Chosen model — "H, the hybrid"

A single full-screen entry session:

- **Sticky header** holds the context that's constant across the whole sitting
  (direction, occasion, date, currency) — set once.
- **One compact add-row** asks only for the per-person bits (şahs, cash, items).
- Confirming a row **commits it immediately** to the DB and drops it into a
  growing **session list** right below, then clears and refocuses for the next.

This gives "everything on one screen" (you watch the gifts accumulate) while
each entry is saved the moment it's confirmed, so nothing is ever at risk and
there's no tall multi-row form to scroll. Rejected alternatives: one-card-at-a-
time with no visible list (A — loses the "see them pile up" feel); draft-all-
then-save (D — tall on mobile, risks losing a half-filled page); roster tap-down
(C — assumes every giver is already in the roster, which fails for received
gifts).

## Terminology (TK)

Per the project glossary (`toy-tk-glossary` memory):

- person → **Şahs** (not "Adam")
- save → **Ýatda sakla**
- delete → **Poz**

New strings are localized TK + RU (Claude owns translation, not Codex).

## Surface & navigation

- New full-screen route: **`BatchGiftScreen`**, pushed from the existing
  "Sowgat goş" FAB on `SowgatlarScreen`.
- It **replaces** `AddGiftSheet` as the primary *add* entry point. `AddGiftSheet`
  is **deleted** once batch entry lands (it has no other caller; batch covers the
  single-gift case fine).
- The screen opens with the direction currently selected on the Sowgatlar tab.

## Sticky header (set once, applies to every gift in the session)

- **Direction** toggle (Alnan / Berlen). Switching it swaps the occasion control
  below and re-scopes what subsequent saves write.
- **Occasion control — direction-aware:**
  - **Alnan (received):** a picker of the host's own toý events
    (Gudaçylyk, Nika, Gelin toýy…). Each saved gift links via `eventId`.
  - **Berlen (given):** a free-text occasion field ("kimiň toýy"), written to
    `occasion`. No `eventId`.
- **Date** — one date for the batch, defaults to today, editable via date-picker.
  Written to every gift's `giftDate`.
- **Currency** — TMT / USD default for the batch, written to every gift's
  `currency`.

Changing a sticky field affects only *subsequent* saves; already-committed
session rows are unchanged.

## Per-row add (the fast path)

A compact row pinned directly under the header:

- **Şahs** — a single typeahead text field:
  - As the user types, existing people whose names match are offered as
    tappable suggestions; tapping one selects that person.
  - If the typed name does not match a selected person, an inline
    **"täze şahs dörediler"** chip appears (a new person will be created).
  - If the typed name is *close to* an existing person (likely duplicate), show a
    **duplicate warning** that offers the existing match to pick instead.
  - There is **no** separate "new person" mode and **no** modal confirmation.
- **Cash** amount + (currency comes from the sticky header).
- **Item chips** — multi-select. Three tiers, all writing to the free-text
  `gift_items.itemType`:
  1. **Fixed presets:** `haly · altyn · lybas · janly` (always shown).
  2. **Recently-used chips:** distinct `itemType` values the user has entered
     before (beyond the presets), surfaced as extra tappable chips so custom
     types become one-tap on repeat. Derived from existing `gift_items` — no new
     storage.
  3. **"+ başga"** — a small free-text input to add a one-off custom item type
     for this gift. Once used it naturally reappears via the recently-used tier.
- **Ýatda sakla** button (also submittable from the keyboard).

**On save:**
1. Resolve the person: a picked existing person, else create one via
   `GuestDao.addPerson(householdId, fullName)` (silent auto-create).
2. `GiftDao.addGift(...)` with the resolved `personId`, the sticky
   direction/eventId-or-occasion/date/currency, the cash amount, and the items.
3. Prepend the new entry to the session list, clear the row, return focus to şahs.

A save is rejected (inline message, no crash) if the şahs field is empty.

## Session list + tally

- Below the add-row: the gifts **added during this session**, newest first, each
  showing name · amount · item chips.
- A running **tally**: count of gifts plus a sum **per currency** (TMT and USD
  kept separate — no conversion).
- Each session row supports **delete / undo**: soft-deletes the gift
  (`isDeleted = true`) and removes it from the list and tally.
- **Full inline edit is out of scope for v1** (there is no gift-update path in the
  codebase yet; building one is deferred). To fix a mistake: undo and re-add.

## Components (units, for isolation & testability)

1. **`personMatch` — pure helper** (no DB, no Flutter):
   - `exactMatch(name, people)` → the person whose name equals the input
     (trimmed, case-insensitive), or null.
   - `likelyDuplicate(name, people)` → an existing person that's a probable
     duplicate of an unmatched typed name (e.g. case-insensitive substring /
     normalized near-match), or null.
   - Fully unit-tested, TDD. This is where the "auto-create vs warn" decision
     logic lives, kept out of the widget.

2. **`BatchGiftController` — Riverpod Notifier**:
   - Holds the sticky context (direction, eventId/occasion, date, currency) and
     the list of entries committed **this session**.
   - `commit({person-or-name, cash, items})` resolves the person, calls
     `addGift`, appends the result.
   - `undo(giftId)` calls `softDeleteGift` and drops the entry.
   - Exposes the tally (count + per-currency subtotals).
   - Tested at the provider level against an in-memory DB.

3. **`GiftDao.softDeleteGift(String id)`** — new DAO method
   (currently `GiftDao` only has `addGift` + the two watch queries). Sets
   `isDeleted = true` and bumps `updatedAt`. TDD'd in `gift_dao_test`.

4. **`GiftDao.recentItemTypes({int limit})`** — new query returning distinct
   `itemType` values from existing `gift_items` (most-recent first), used to
   build the recently-used chip tier. Excludes the fixed presets at the UI layer
   (or the query, whichever is cleaner). TDD'd.

5. **`BatchGiftScreen`** — UI wiring only; sticky header, add-row, session list.
   No business logic beyond presentation.

## Data model

No schema change. Reuses existing columns:
`gifts(personId, direction, eventId, occasion, cashAmount, currency, giftDate,
note, isDeleted)` and `gift_items(giftId, itemType, quantity)`. `addGift`'s
existing signature already covers everything the batch flow writes.

## Testing strategy (TDD)

- **`personMatch`** — pure unit tests: exact match (case/whitespace), no match,
  likely-duplicate hit/miss, empty input.
- **`GiftDao.softDeleteGift`** — DAO test: a soft-deleted gift drops out of
  `watchRecentGifts` / `watchPersonGifts`.
- **`GiftDao.recentItemTypes`** — DAO test: returns distinct custom types,
  most-recent first; empty when no items.
- **`BatchGiftController`** — provider tests against in-memory DB: commit creates
  a gift with the sticky context applied; commit with a new name auto-creates the
  person; undo soft-deletes and updates the tally; per-currency tally is correct.
- Widget-level interaction (focus return, chip toggles) verified manually /
  light widget test; not the primary safety net.

## Out of scope (YAGNI)

- Per-row overrides of note / occasion / date (sticky-only for v1).
- Full inline editing of a committed gift.
- A fully editable / persisted personal preset chip list with rename/remove
  management (option "C" — a Settings-level follow-up). v1 grows the chip set
  organically via recently-used types instead.
- Cross-currency tally conversion.
- Importing a list of names to pre-seed rows (the Myhmanlar bulk-add already
  exists if the user wants people in the roster first).

## Follow-ups unlocked / adjacent

- When the older tabs get their l10n + glossary sweep, move "Adam" → "Şahs" in
  the Myhmanlar matrix (see `toy-tk-glossary`).

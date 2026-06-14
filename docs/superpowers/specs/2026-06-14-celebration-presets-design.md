# Celebration presets & event editing — design

**Date:** 2026-06-14
**Status:** Approved (design); pending spec review → implementation plan
**Supersedes/extends:** Tier 2 of the post-build roadmap ("event editing on the Toý tab")

## Problem

Toý depderi currently force-seeds a single celebration shape: the 4-event Turkmen
wedding sequence (Gudaçylyk → Nika → Gelin toýy → Oglan öýi toýy), and the event
sequence is **read-only** (`ToyDao` exposes only `watchActiveToy` / `watchEvents` /
`_headcount`). But "toý" in Turkmen means *celebration/feast*, not *wedding*, and the
same guest + budget engine serves a wide family of gatherings. Two gaps:

1. **No event editing** — users can't rename, reorder, delete, or add events, so the
   wedding template can't be adapted to their actual celebration.
2. **Wedding-only framing** — there's no way to start a non-wedding celebration.

## Domain model: celebration shapes

User-confirmed (2026-06-14). The app serves a wide family of Turkmen celebrations. The
guest + gift + budget + loan engine stays **identical for all of them** — every
celebration gets the full 5-tab app. The only real difference between celebrations is
their **event shape** and their default budget categories:

| Shape | Celebrations | Events |
|---|---|---|
| **Multi-day wedding** | Toý (wedding) | 4-event sequence (Gudaçylyk · Nika · Gelin toýy · Oglan öýi toýy), with bride/groom/joint sides |
| **One-day feast** | Sünnet toýy, Doglan gün, Bäbek toýy, Sadaka, Aýdylan, Gulluk toýy, Diplom toýy, Agyz açar, Gurbanlyk, Jaý toýy, Boş | a single seeded event |

Notes:
- **Sünnet toýy is a one-day feast**, not a multi-day sequence — it sits with the other
  single-event celebrations, not with the wedding.
- **Sadaka / Aýdylan / Gurbanlyk** are votive / hosting / giving-out feasts (a vow or
  recovery from illness → sacrifice an animal → gather the *oba* and family). In practice
  these hosts don't collect incoming gifts — but the gift ledger is always *available*
  and simply goes unused; the app does not hide or gate it.

## Decisions (locked during brainstorming)

1. **Presets enter via a first-launch picker only** — no mid-life template switching.
   Since no data exists at first run, there is zero data-loss risk. Fits the v1
   single-active-toý decision.
2. **Preset set (v1):** Toý (wedding, multi-event), then single-event:
   Sünnet toýy, Doglan gün, Bäbek toýy, Sadaka, Aýdylan, Gulluk toýy, Diplom toýy,
   Agyz açar, Gurbanlyk, Jaý toýy, Boş.
3. **All celebrations keep the full flat 5-tab IA** (Toý · Myhmanlar · Sowgatlar ·
   Býujet · Başga). The Sowgatlar (gifts) tab and loan tracking stay present for every
   celebration whether or not the host uses them. **No dynamic tabs, no gifts/loans
   feature flag, no per-celebration tab hiding** — the previously-locked IA is unchanged.
4. **Wedding is the only multi-event preset;** every other preset seeds a single event.
5. **Build in two stages:** event-editing CRUD first (no schema change), presets +
   picker second.

## Architecture

### Data model (Toý table — one new column)

- `celebrationKind` (TEXT, nullable) — preset id: `wedding`, `sunnet`, `doglan-gun`,
  `babek`, `sadaka`, `aydylan`, `gulluk`, `diplom`, `agyz-acar`, `gurbanlyk`, `jay`,
  `custom`. `null` ⇒ toý not yet configured ⇒ picker redirect fires. Also drives the
  Toý-tab title and the wedding-only side field.

This is the **only** schema addition (gifts/loans stay always-on, so no `giftsEnabled`).
It still requires a **Drift migration + schema-version bump**. The backup format embeds
the schema version and serializes the Toý row, so `backup_service.dart` and
`test/core/services/backup_roundtrip_test.dart` must be updated in the same stage (the
round-trip test asserts the bumped version + the new column survives export/import).
Storing the kind (rather than inferring "configured" from event count) keeps the picker
redirect robust — deleting all events must not bounce a configured toý back to the picker.

### Presets registry (pure Dart, no DB)

A `const` registry — single source of truth read by both the picker and the seeder:

```
CelebrationPreset {
  String id;                 // 'wedding', 'sunnet', ...
  String nameKey;            // l10n key for the display name
  List<PresetEvent> events;  // (nameKey, side, sortOrder) — wedding has 4, others 1
  List<PresetCategory> budgetCategories; // (nameKey, sortOrder)
  PresetGroup group;         // toylar | dini | beyleki (picker grouping)
}
```

- **Wedding:** 4 events (current), wedding categories (Toý mekany · Naharlar · Eşikler ·
  Saz/bagşy · Ulag · Sowgatlar · Beýleki).
- **Sünnet & other named -toý feasts (gulluk, diplom, jaý, babek):** 1 event, generic
  vendor categories.
- **Other feasts (doglan-gun, sadaka, aydylan, agyz-acar, gurbanlyk):** 1 event, generic
  vendor categories (Mekan · Naharlar · Wideo/operator · Bagşy/Saz · Çadyr · Ulag ·
  Beýleki).
- **Boş:** 1 empty, user-named event, generic vendor categories.

Pure data ⇒ unit-testable in isolation (good Codex target once the file exists).

### First-launch flow

1. DB seed creates the household + an **unconfigured** toý (`celebrationKind = null`, no
   events seeded). (Change from today, which seeds the wedding events directly.)
2. Router redirect (after the existing onboarding + PIN gates): active toý
   `celebrationKind == null` ⇒ redirect to `/setup`.
3. `/setup` = preset picker screen, presets grouped *Toýlar · Dini · Beýleki*.
4. On select: write `celebrationKind`, seed the preset's events + budget categories, then
   `go('/app/home')`.

### Event editing (Toý tab)

`ToyDao` gains: `addEvent`, `renameEvent`, `deleteEvent`, `reorderEvents`.

UI on the Toý tab:
- FAB "Dabara goş" → add-event sheet (name; **side** picker shown only for the wedding
  kind, otherwise neutral/joint).
- Tap a tile → rename dialog.
- Swipe → delete, with a confirm dialog when the event has guests or gifts attached.
- Drag-handle reorder (`ReorderableListView`) persisting `sortOrder`.

### Localization

Preset names + all new UI strings land in `app_tk.arb` + `app_ru.arb` (Codex hand-off
after the screens exist and reference the keys).

## Build stages

### Stage 1 — Event editing CRUD (no schema change)
- `ToyDao`: add/rename/delete/reorder events.
- Toý tab: FAB add sheet, rename dialog, swipe-delete + confirm, drag reorder.
- Tests: `ToyDao` CRUD (round-trip, reorder persistence, delete-with-dependents guard).

### Stage 2 — Presets + picker (schema change)
- Toý table: `celebrationKind` column + Drift migration + version bump.
- Presets registry (pure Dart).
- Seed change: unconfigured toý at first run.
- `/setup` picker screen + router redirect.
- `backup_service` + round-trip test updated for the new schema.
- Tests: presets registry invariants, migration, backup round-trip.

## Testing strategy

- **Presets registry:** unique ids; wedding has 4 events and every other preset has
  exactly 1; every preset has a non-empty budget-category set; every `group` value valid.
- **ToyDao CRUD:** add/rename/delete round-trip; reorder persists `sortOrder`; deleting
  an event with invitations/gifts behaves per the guard.
- **Migration:** old DB (pre-column) opens, migrates, `celebrationKind` defaults null.
- **Backup round-trip:** bumped schema version + new column survive export/import;
  tampered checksum / too-new version still raise the right exceptions.

## Out of scope (v1 / YAGNI)

- Mid-life template switching / re-running the picker.
- Multi-active-toý (paid archive, later — no IA rebuild needed).
- Per-event custom budget categories beyond the seeded set.
- Any gifts/loans feature flag or dynamic tabs — all celebrations get the full 5-tab app.

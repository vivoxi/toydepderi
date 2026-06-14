# Toý depderi — session handoff (2026-06-14)

Pick up here in a new chat. Project memory (auto-loaded) already covers the big
locked decisions; this file captures in-flight state and conventions.

## What this app is
Turkmen celebration planner + gift ledger. Flutter + Drift (SQLite), Riverpod,
go_router. Offline-only, no backend/accounts/cloud. Fork-and-strip of the sibling
`hasap_depderi` accounting app. 5-tab IA: Toý · Myhmanlar · Sowgatlar · Býujet · Başga.

## Done this session (all on `main`, all tests green — 186 at last run)
- **Settings cleanup**: removed rate engine, expenses toggle, auto-apply-credit, dead recycle-bin crash link.
- **Stage 1 — event editing** (Toý tab): `ToyDao` add/rename/delete(soft-archive)/reorder + UI (add sheet, rename dialog, swipe-delete w/ confirm, drag reorder).
- **Stage 2 — celebration presets**: `Toys.celebrationKind` column (schema v2 + migration + codegen), pure-Dart presets registry (12 presets), `SetupService.applyPreset`, first-launch `/setup` picker + router redirect gate, backup round-trips the new column. Seed deliberately untouched (null celebrationKind = needs-picker) so existing tests stayed green.
- **l10n** for the NEW screens only (setup picker + Toý tab) in TK+RU.
- **Terminology**: delete = «Poz» (see memory `toy-tk-glossary`).
- **Make-or-break #1 — Myhmanlar**: `GuestDao.addPeople` (bulk) + `invitationPartySizesProvider`; matrix cells tap-to-invite / long-press-to-set-party-size (count badge when >1) + "Birbada goş" multi-line bulk-add sheet.
- Merged 2 Codex test files (task_providers, guest_providers).

## Specs & plans (committed under docs/superpowers/)
- `specs/2026-06-14-celebration-presets-design.md` — the presets/event-editing design.
- `plans/2026-06-14-event-editing-stage1.md` — Stage 1 (done).
- `plans/2026-06-14-celebration-presets-stage2.md` — Stage 2 (done).

## NEXT TASK (recommended): Sowgatlar batch gift entry (make-or-break #2)
The post-wedding retention core. Today `lib/features/gifts/presentation/sowgatlar_screen.dart`
(~205 lines) lists recent gifts + has a direction toggle, but entering a gift is one-at-a-time.
Need a fast **sequential** flow: log gift → save & immediately start the next, without
re-opening forms. `GiftDao.addGift({personId, direction, eventId?, occasion?, cashAmount,
currency, date, note?, items})` already exists. Brainstorm the flow (quick-add person inline?
keep direction/event sticky between entries? cash + item chips?) before building. Follow the
project workflow: brainstorm → spec → plan → execute, TDD on the DAO/provider, commit per step.

## Open follow-ups (after #2)
1. Wedding **side-picker** in the add-event sheet (gated on `celebrationKind == 'wedding'`; `ToyDao.addEvent` already accepts `side`).
2. **App-wide l10n** for older tabs (Myhmanlar, Sowgatlar, Býujet, Başga, Settings) + öçür→poz sweep + registry preset/event/category names. Claude does the language part, NOT Codex.
3. **Festive visual skin** — the design pass, intentionally LAST (build-order discipline).
4. **Invitation card-image engine** — largest net-new.

## Codex queue (handed off, awaiting review/merge)
Two prompts were given to the user to run; when they land, review for invented values then merge:
- `test/features/gifts/gift_providers_test.dart` (recentGifts direction filter, personGifts both directions, direction default).
- `test/features/toy/toy_providers_test.dart` (toyTotalGuestsProvider = MAX not sum; toyEvents order/archived; empty=0).
Locate via `git worktree list` (Codex works in `/private/tmp/...` worktrees, often leaves files UNCOMMITTED). Copy newest file into main, run, commit, then prune the worktree+branch.

## Conventions / gotchas
- **Commits go straight to `main`** (repo convention this whole project); end messages with `Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>`. Commit only when the user asks (they've been fine with doc/feature commits as work lands).
- **Codex = non-UI, disjoint test files ONLY.** Never UI/taste. Never translation (memory `codex-not-for-translation`). Always tell it to work in its own worktree and derive expected values from real behavior (it has a history of inventing them).
- **`flutter test ... | tail` masks the exit code** in `&&` chains — check exit codes explicitly or don't pipe.
- **Drift**: after changing a table, run `dart run build_runner build --delete-conflicting-outputs`; the `.g.dart` is committed. l10n: edit `lib/core/localization/l10n/app_tk.arb` (template) + `app_ru.arb`, then `flutter gen-l10n`; generated `app_localizations*.dart` are committed.
- **Read-once tool guard**: if a large file won't re-Read, edit a `/tmp` copy and `cp` it back, or read a small line-range.
- Seeded ids for tests: household `hh-default`, toý `toy-default`, events `evt-gudacylyk/evt-nika/evt-gelin-toyy/evt-oglan-oyi`, categories `cat-toy-mekany` etc.

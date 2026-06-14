# Toý depderi — Turkmen Household Wedding & Gift Ledger
## Project plan v3

**One-line:** An offline, no-account Turkmen/Russian app for a family's toý — guest lists, event sequence, budget, invitations, and, above all, the long-term sowgat/serpaý ledger of who gave what and what your family gave back.

---

## Core thesis

*Toý depderi* is not a wedding planner translated into Turkmen. It is the digital version of the family toý notebook.

- The **planner** features get the app installed during a wedding (guest lists, events, budget, invitations, tasks).
- The **gift/reciprocity ledger** keeps it installed for years — who came, what they brought, what we gave back, what's appropriate when their son or daughter marries next.
- The **backup system** is what makes that promise real, because a decade-long record that lives on one phone is a record waiting to be lost.

> The toý is the acquisition event. The sowgat ledger is the retention engine. The backup protects the promise. The household record is the moat.

**Positioning:** *Myhman, çykdajy we sowgat depderi — bir ýerde.* ("Guests, costs, and gifts — in one place.") "Planner" sounds temporary; *depderi* sounds permanent. Lead with permanent.

---

## Competitive position

- **Global:** mature and irrelevant in the right way — MyWed, Zola, WeddingWire. All cloud-synced, single-ceremony, registry-centric, vendor-marketplace models that cannot exist in this market and none in Turkmen.
- **Local:** none surfaced (standard manual check of IMO channels and local APK stores before building).
- **The gap is cultural-structural, the durable kind:** Turkmen event reality, family-side reality, gift reciprocity, offline phone-passing usage, local language, private household records. No global player will model this, and the mismatch isn't fixable by translation.
- **AI resistance:** high. This is planning *state*, not information. A chatbot can draft a checklist once; it cannot *be* the living household record a family keeps for a decade.

The moat is **ledger + language + offline + reciprocity** — not deep event-sequence modeling (we deliberately keep that light; see Cut list).

---

## Non-negotiable principles

### 1. Single-household first
V1 is **not** a shared two-family system. Each install belongs to one household / one family side. Other sides can appear as *labels*, never as collaborators in the same database. No bride/groom sync, no shared permissions, no accounts. That complexity drags in a backend and kills the architecture; the two sides plan separately in reality anyway, and share artifacts cover the coordination that actually happens.

### 2. Gift ledger before planner complexity
The planner gets the app installed; the ledger keeps it installed. Core objects: person/family, event, invitation, gift received, gift given, relationship/note, search history. **Killer screen:** search a family name → what they gave us, what we gave them, at which events → what's appropriate next.

### 3. Backup is part of the product, not a utility
Promise: *"your family notebook, made safe."* The privacy story is **not** "data can never leave the phone." It is:

> Data never goes to *our* server. It stays on your phone unless *you* export a backup to *your own* storage.

**Head start:** hasap_depderi's `backup_service.dart` already does the zip export + restore preview below; Toý inherits it and adds the SAF auto-backup + last-backup home state.

Backup design (decided):
- **Plain `.zip` backup, no encryption key.** The records are *socially* sensitive, not *fraud* sensitive — no passwords or payment credentials. The dominant threat is **loss**, not interception, and a forgotten passphrase would re-create the loss it was meant to prevent. So: no key by default.
- **Optional passphrase, default OFF** — present only for families who know they share storage (a shared Google account, a passed-around phone). Most users never touch it.
- **Automatic backup** via Android Storage Access Framework: user picks a personal folder / Drive location once (grant persists), a scheduled background job writes the zip there.
- **Loud last-backup state on the home screen** — "Last backup: 3 days ago," turning prominent when stale. A silent-failing auto-backup is worse than none; it manufactures false confidence.
- **One-screen new-phone restore flow** with a restore *preview* before importing.
- Default backup target is the user's **personal** storage; sharing the *file* is a deliberate act, separate from sharing *cards*.

### 4. No guest cap in the core product
Limiting the guest list makes a prestige cultural app feel like it misunderstands the scale of a real toý, and paywalling mid-planning is a trust violation at the worst moment. Free core includes **unlimited guests and unlimited gift records.** Monetize cosmetics and archive, never the cultural core (see Pricing).

---

## Data model

**The most important decision: `Person` is not the same as `Guest`.** A person persists across many years and events. A guest record is one person's participation in one event. Get this wrong and the multi-decade ledger is impossible regardless of UI.

**Terminology (TK, decided 2026-06-14):** the user-facing word for a generic toý event is **«Dabara»** (section header «Dabaralar», add button «+ Dabara goş»). Internal table/code name stays `event`. Each actual event keeps its **natural name** (Gudaçylyk, Nika, Gelin toýy, Oglan öýi toýy…), shipped as an **editable template** — users rename, reorder, delete, and add their own. Dabara was chosen for warmth over the more precise but clinical «Çäre»/«Waka»; the natural per-event names carry the accuracy.

Core tables (finalized 2026-06-14):
- `toy` — the wedding instance; groups events/budget/tasks. v1 seeds one active toý; makes the future multi-toý archive a non-migration.
- `household` — the family using the app (one row v1)
- `person` — persists across years; the address book + ledger subject
- `event` — user-facing «Dabara»; one stage of the toý sequence (date, venue, side, guest list, costs)
- `guest_invitation` — one person's participation in one event; `partySize` (per event) drives live headcount
- `gift` — **one table, `direction` = received/given** (not split). Received → our `eventId`; given → free-text `occasion` (someone else's toý). Holds optional cash + currency.
- `gift_item` — line items under a `gift` (haly, janly, altyn, lybas…); one gift = cash + several items
- `budget_category` — neutral presets + custom; holds `plannedAmount`
- `expense` — actual spend against a `budget_category` (and optional `eventId`)
- `loan` — toý-financing borrowing (lender `person`, amount, currency, date, optional due date, direction); under Býujet, **separate from gifts**
- `loan_payment` — repayments against a `loan`; running balance = amount − Σ payments
- `task` — keyed to the sequence (optional `eventId`), assignee label, done flag

Money = integer minor units (×100). Currency per amount is **TMT or USD, no conversion** (diaspora/gold tagging without a rate engine). Last-backup info folds into `app_settings` (no separate `backup_metadata` table). Schema starts at version 1 (fresh app).

**Second key decision: a gift is a header + line items, not a single amount.** `gift_received` / `gift_given` hold the person, event, and an optional cash amount; `gift_item` holds the named non-cash components (type, quantity, optional note). *"Myrat kaka: 5000 manat, haly, 1 janly"* = one gift row (5000) + two item rows (1 carpet, 1 livestock). This also means reciprocity is **fuzzy by nature** — mixed cash+item gifts have no clean monetary equivalent — so the killer screen *shows the full history* and never pretends to compute an exact "you owe" figure.

**Toý-financing loans (karz/bergi) — IN v1, scoped + separate from gifts (decided 2026-06-14).** Families borrow from relatives/friends to fund the toý, so v1 tracks that: money borrowed to pay for *this* toý + repayments against it. Hard constraints:
- **Never in the gift ledger.** A loan is an explicit debt with expected repayment and a running balance; a gift is fuzzy social reciprocity that must *never* be computed as "owed." Folding loans into Sowgatlar would poison the reciprocity view. Loans live under **Býujet** (financing), as their own concept.
- **Scoped to toý-financing, not a general karz ledger.** Year-round personal lending (funerals, building, medical) is broader than weddings and closer to hasap's domain — that stays a future portfolio candidate ("Karz depderi"), not v1.
- **Reuse, don't reinvent:** hasap's tested receivable/payable + repayment logic is in git history (`ebe76b0`); lift the *patterns*, but with a simpler schema — new `loan` + `loan_payment` tables hanging off `person`. Running balance = loan amount − Σ payments.

**Schema confirmation (replaces interviews):** before locking these, glance at **one or two real gift notebooks** (own family / a relative) — 20 minutes, not research — to confirm the exact columns (cash, the common item types families actually write, relation, event) and the same-name disambiguation convention. This is *data shape*, the one thing expensive to migrate after families accumulate a year of records.

---

## V1 scope

1. **Household setup** — name; main language (**Turkmen in Latin script, or Russian** — Cyrillic-Turkmen is out of scope for v1); optional region label; backup setup.
2. **People / family directory** — name, relationship, optional phone, disambiguation notes ("Marydaky Aman," "daýy tarapy," "işdeş," "oba").
3. **Event sequence** — editable; each event has date, place, guest list, budget, notes. Templates exist, but every event is optional, renamable, reorderable. The app never lectures a family on what their toý should contain.
4. **Guest list per event** — invited → confirmed → attended; bulk-add household/group; search-first entry; fast headcount by event; exportable headcount card.
5. **Gift ledger** — incoming (who gave what at our event) and outgoing (what we gave at others', logged over years); search by person/family; long-term history view. Two realities the entry UX must serve:
   - **A gift is multi-component.** One person's gift is often cash *and* items at once — *"Myrat kaka: 5000 manat, haly, 1 janly."* A gift record is one money amount **plus** zero or more named items (carpet, livestock, gold, fabric, appliance, custom), each with a quantity. Never a single money field.
   - **Capture is post-event and batch.** Families record gifts two ways: replaying the **toý video** (gifts are announced/visible on the recording and entered afterward) or transcribing the **door-keeper's notebook**. So the primary flow is a fast sit-down session of *add person → cash → items → next*, optimized for entering dozens of records in one sitting — not just live one-off capture. Sequential, keyboard-light, resumable.
6. **Budget** — planned vs actual; per-event and whole-toý; neutral default categories + free custom categories (families name galyň-adjacent costs themselves; the app never names them first); vendor deposits/payments as simple records, **not "debt" language**.
7. **Invitation cards** — Turkmen/Russian text, date, venue, names; shareable watermarked image (organic distribution).
8. **Backup & restore** — as in Principle 3.

---

## The make-or-break UX: the guest×event matrix

The hardest screen is not budget or cards. It is the guest/event matrix: 300+ people, multiple events, same-name disambiguation, household bulk actions, fast search, cheap Android phones, older users / phone-passing.

**Benchmark:** add a household of guests to one or more events **faster than writing it on paper.**

This is the one screen where vibe-coding speed is a *trap* — code that compiles is not UX that works. Protect real-device iteration with a real (older) user before launch even on the compressed timeline.

**The second demanding flow: batch gift entry.** After the toý, someone sits down with the video or the door-keeper's notebook and enters dozens of mixed cash+item gifts in one session. This flow lives or dies on *throughput*: minimal taps per record, item types as one-tap chips (haly, janly, gold, fabric…), running auto-save, and pick-up-where-you-left-off so a two-hour video session can span several sittings. Treat it as a sibling to the matrix, not an afterthought.

---

## Navigation skeleton (locked before build)

The information architecture is decided up front because navigation structure is the one thing that's expensive to rework after the app is built; the visual skin (festive brand, card art) is deferred because it's a cheap theme-token swap on the inherited design system.

**Five flat bottom tabs** — order left→right, with the retention core **centered**: Toý · Myhmanlar · **Sowgatlar** · Býujet · Başga.

| Tab | TK label | Holds | Note |
|---|---|---|---|
| Home | **Toý** | Event sequence (the spine) + dashboard; the loud headcount-per-event number | planning home base |
| Guests | **Myhmanlar** | The guest×event matrix | make-or-break #1 |
| Gifts | **Sowgatlar** | Batch gift entry (make-or-break #2) + reciprocity search | **center tab** — retention core; household-wide under the hood |
| Budget | **Býujet** | Planned vs actual per-event/whole-toý; vendor deposits & payments | |
| More | **Başga** | Işler (tasks), Adamlar (people), invitation cards, → Sazlamalar (settings, which holds backup/license/dil) | low-frequency hub; "Başga" = "Other" (Köpräk was a stiff calque of "More") |

Sowgatlar sits in the center slot deliberately: it is the one tab opened for the app's whole multi-decade life (the planning tabs go quiet after the wedding), so it gets the most reachable position.

**Two scopes, one bar.** Most tabs (Toý, Myhmanlar, Býujet) are scoped to one toý; the ledger (Sowgatlar) and the underlying people list are household-wide and outlive any single toý. v1 assumes a single active toý, so a flat bar is correct and simplest for older users / cheap phones. The multi-toý archive (a paid feature) does **not** require an IA rebuild: when it ships, the toý-scoped tabs gain a toý-switcher control at the top — the tab structure stays put.

**Why the ledger gets its own top-level tab** rather than being buried under "this wedding": the post-wedding retention user opens the app years later only to check reciprocity ("we're attending their son's toý — what did they give us?"). For them the planning tabs go quiet and Sowgatlar is one tap away. The toý is the acquisition event; the ledger is the product that stays.

---

## Privacy & sharing

Privacy is also about what the app *exports*. Default to safe; make sensitive exports explicit.

- **Safe to share:** invitation card, event schedule, total headcount for one event, personal checklist.
- **Risky (explicit only):** full guest list, who is *not* invited, who gave how much, two-family cost comparison.

In a two-family wedding, *who's not invited to which event* is socially explosive — never let it leave by default.

---

## Pricing

Prestige-first: generous core. **Free:** unlimited guests, unlimited gift ledger, basic budget, basic events, basic invitation cards, backup/restore. **Possible paid later:** premium card/typography packs, watermark removal, advanced/styled exports, multi-toý archive (second child's wedding beside the first's records), and — only if the market screams — cloud sync / shared family access.

Honest expectation: **v1 monetization is near zero, by design.** The payment is brand reach. Diaspora (Istanbul/Moscow) have Play Billing and a sharper organizational need; they're the first realistic payers — but note their core want is remote coordination (sync), which is deliberately deferred, so expect that request.

---

## Engineering — fork hasap_depderi, strip the cloud, build Toý on top

**The platform already exists.** `hasap_depderi` — the founder's offline-first trader-accounting app for the same market — is built on the exact stack this plan specced (Flutter + Drift + Riverpod + go_router + freezed, `intl`/`flutter_localizations`, `archive` for zip, offline-JWT licensing). **Toý is a fork-and-strip of it, not a from-scratch build.** That moves this from ~9/10 effort toward ~6/10 and makes August credible.

**Lift almost directly (domain-independent — already built in hasap):**
- Persistence base — `core/database/app_database.dart` (Drift setup, migrations, DAO patterns).
- **Backup/restore — most of Principle 3 already exists:** `core/services/backup_service.dart` does zip export via `archive` and ships a `BackupPreview` (restore preview). *To add for Toý:* SAF persisted-folder auto-backup + scheduled job + loud last-backup home state + new-phone guide.
- Localization — `core/localization` with TK/RU `.arb` files **and `tk_material_localizations.dart`** (Turkmen isn't a built-in Flutter locale; this work is done).
- Licensing/activation — offline JWT verification (`license_public.pem`), `entitlement_engine`, `free_limits`, `upgrade_sheet`. Re-tune free limits for Toý (unlimited guests + ledger); the engine is reusable.
- **Fonts — the long pole is retired:** NotoSans (Cyrillic + Latin Extended, covers Turkmen diacritics ä ö ü ý ž ç ş ň), SIL OFL, already bundled offline. No font licensing procurement needed.
- Design system/theme, routing, bootstrap, common widgets, settings, onboarding scaffolding; contact import (`features/contacts`); PDF/Excel/image export libs.

**Strip out (Toý is no-server):** Supabase coupling is shallow — **9 files**, all behind clean boundaries. Delete `cloud_backup_service.dart`, `license_service_supabase.dart`, `trial_service_supabase.dart`, `voice_parse_service_supabase.dart`, `features/auth/`; unwire `main.dart`, `bootstrap/service_locator.dart`, `core/config/runtime_config.dart`, and the cloud bits of `settings_screen.dart`. The Drift store is already the primary; cloud is a bolt-on, not a spine.

**Also drop `features/voice` + `features/smart_add`:** they depend on Gemini (cloud AI) — a recurring per-use cost and a server dependency that contradicts the offline no-server model. Out of scope for Toý v1. (Batch gift entry stays manual: one-tap chips + fast sequential entry, no AI.)

**Build net-new for Toý (no equivalent in hasap):**
- Data model: Person≠Guest, `event`, `guest_invitation`, the gift ledger (`gift_received`/`gift_given` + `gift_item`), reciprocity search.
- Guest×event matrix and batch gift entry (the two make-or-break flows).
- Event-sequence template engine.
- **Invitation card-image engine** — hasap exports PDF *statements*, not styled card images. New work, but `pdf`/`image`/`google_fonts` + the bundled font are in place.

**Fork discipline (the cost of forking):** the two apps' shared code will drift apart — a backup fix in one won't reach the other. Accept that for now to hit August. When app #3 (Saglyk / health) starts, treat the **intersection of hasap + Toý** as the proven definition of the shared platform and extract it into a package *then* — driven by two real uses, not guessed from one. Until then, keep the lifted pieces in clearly-bounded `core/` modules so a later extraction is a move, not a rewrite.

**Platform: Flutter, not native — decided even with iOS users in mind.** Native (SwiftUI) does beat Flutter on iOS for platform fidelity, Dynamic Type / VoiceOver depth, and the last 5% of "feels like a first-party Apple app." But that advantage is largest for animation-heavy, OS-integrated consumer apps — and a gift ledger / planner (forms, lists, search, a matrix, a budget) is exactly the category where the native gap is smallest and mostly cosmetic. The decisive factors point the other way: the market is **Android-dominant** (iOS = diaspora + affluent minority), it's a **three-app portfolio** where native means six codebases and split focus (less polish, not more), and the existing fork is already clean and tested. Going native would trade a small, mostly-cosmetic iOS gain for abandoning a shared, working codebase. **The real risk is not Flutter — it's shipping a Material-looking app on iOS.** So the obligation that comes with this choice: spend deliberate iOS-adaptive polish — system font (SF) on iOS, Cupertino navigation/sheets/switches, the native iOS share sheet (invitation cards + backup), real haptics, Dynamic Type, correct back-swipe and scroll physics; Impeller (default) handles smoothness. Reverse this only if iOS ever becomes the primary market for an experience-critical app — and even then, "brand app" here means beautiful cards + a festive skin, both fully achievable in Flutter, not deep iOS-system integration.

---

## Validation — the leading indicator

The retention thesis ("opened for a decade") can't be proven in the build horizon — but its first proof *can*. During the pilot, watch the one behavior that matters: **does a family that finished its own toý open the app and log an *outgoing* gift at the next wedding they attend?** That's the same household later in its reciprocity life — not a new user segment. If they reach for it unprompted, the moat is real. If they never reopen after their own wedding, the ledger is dead and you learn it in weeks, not years. Instrument the outgoing-gift flow to make that moment effortless and observable.

---

## Distribution

The strongest channel is the **social artifact**, not the venue.
1. Invitation cards with watermark → into every invited household.
2. Family-chat schedule/headcount cards.
3. Word of mouth through mothers, sisters, brides, grooms.
4. Wedding photographers/videographers, musicians.
5. Bridal/fabric (overlaps the tailor app — every köýnek order is a wedding signal) and gold shops.
6. Toý service providers.
7. Diaspora families planning from Turkey/Russia.

Venue managers may help later but need an incentive — **do not depend on them for launch.**

---

## Timeline — go live August 2026 (soft launch), season GTM autumn 2027

Compressed by vibe coding (plumbing collapses), by skipping interviews (founder-sourced culture), **and by forking hasap_depderi** (DB, backup, localization, licensing, fonts, theme already exist). Remaining wall-clock-bound items — guest-matrix iteration, batch-entry iteration, pilot, store review — do **not** compress; protect them.

| Window | What |
|---|---|
| Now → late Jun 2026 | Glance at 1–2 real gift notebooks (schema confirm). **Fork hasap_depderi, strip Supabase/auth**, stand up the Toý data model (Person≠Guest, event, gift+gift_item) on the inherited Drift base. |
| Jul 2026 | Toý core (person/event/guest/gift/budget); **guest-matrix + batch-gift-entry UX weeks** with real-device validation; gift ledger + search-by-family; build the invitation card-image engine (net-new). |
| early Aug 2026 | TK/RU polish, activation, backup/restore hardening, internal testing on cheap Androids, store review. |
| **Aug 2026** | **Go live (soft launch)** + concurrent pilot with 1–2 real families. Watch the leading indicator. |
| Autumn 2026 | Catch the tail of the season; seed cards/ledger into family chats; iterate from pilot. |
| Jun–Jul 2027 | **Full GTM**, ~2–3 months before the autumn-2027 high season — the plan-from-scratch cohort. |

> Confirm the autumn-2027 high-season window and the fasting month to avoid for your region before locking the 2027 GTM date — that's the one fact not to guess.

---

## Explicitly cut from v1

Cloud sync · accounts · two-family collaboration · voice / AI-assisted entry (Gemini = recurring cost + server dependency) · RSVP/web invitations · vendor marketplace · floor-plan seating editor · photo gallery · complex regional rule engines · guest-limit monetization · heavy multi-user permissions · honeymoon/registry anything.

Two-device sync is the most-requested feature you must resist: it drags in accounts and a backend and kills the architecture. Revisit only if the market screams post-launch.

---

## Future: the services ecosystem (and why it stays separate)

A recurring temptation will be to add a **vendor directory** — hairdressers, toý organizers, photographers, venues — with **photos, ratings, and sponsorships.** The instinct is right that this is where the money is; the conclusion is that it must **never live inside the ledger app.** It is a different product, not a feature.

Why it's out of scope for Toý depderi itself:
- **It breaks the architecture that *is* the moat.** Listings, images, reviews, and sponsor content all require a backend, hosting cost, and moderation — re-introducing the cloud dependency, running cost, and account model we deliberately stripped out. That rebuilds MyWed, the model the plan says can't exist in this market.
- **Open ratings are a cultural landmine here.** In a tight community where everyone knows everyone, a public low rating of a local vendor is a social insult with real consequences, and fake/retaliatory reviews poison it fast. Open reviews are the wrong mechanism for this society.
- **Sponsorship erodes the one asset you can't rebuild — trust.** Ads beside *"who gave us 5 000 manat"* betray the *"your family's private notebook, made safe"* promise that drives decade-long retention. For the same reason, **never put a sponsor logo on invitation cards** — they're the viral engine precisely because they're a tasteful family artifact, not an ad.

The right way to capture the ecosystem's value (later, only if pursued):
- **Trusted free tool first → it earns the audience → the audience makes a services play possible** — as a **separate surface (own app or web), never mixed into the ledger.**
- **Curated editorial guide, not open ratings** — a vetted "toý hyzmatlary" recommended-vendors list fits the culture; a public review system does not.
- **Treat it as a media/directory business, not a software feature** — paid placement + curation is a sales-and-content operation, a different muscle with its own economics (and dependent on local payment/connectivity maturing).

Sequencing: trust and install base first; ecosystem monetization is a **v2+ separate bet**, worth making only after Toý has the families.

---

## Risks

| Risk | Mitigation |
|---|---|
| Data loss of a decade-long record (now the headline risk) | Backup is a core feature, **mostly inherited from hasap** (zip + restore preview): add auto-backup, loud last-backup state, new-phone guide. Plain zip avoids the forgotten-key failure mode. |
| Two apps' shared code drifts apart after the fork | Accept for August; keep lifted pieces in bounded `core/` modules; extract a real shared package when app #3 starts, from the hasap+Toý intersection. |
| Cultural model wrong | Founder-sourced + 1–2 real notebooks for schema; everything editable; app never names sensitive categories first; region as a label, not a rule engine. |
| Guest-matrix UX too slow on cheap phones | Dedicated design + real-device validation with an older user; search-first; household bulk actions; faster-than-paper benchmark. Don't let vibe-coding speed skip this. |
| Compressed timeline ships a broken core screen | Protect the remaining wall-clock items (matrix iteration, batch-entry iteration, pilot, store review); they don't compress. (Fonts and backup no longer on this list — inherited from hasap.) |
| Two-family sync demand | Resist; share artifacts instead; revisit only if market screams. |
| Galyň/economics sensitivity | Custom categories named by users; neutral defaults; no "debt" framing; no editorial. |
| Share artifact leaks guest data | Safe exports by default; sensitive exports explicit. |
| Churn after the wedding | The gift ledger; market as "the family's toý record," validated by the leading indicator. |
| Platform doesn't actually reuse (app #3 not cheap) | Partly de-risked — hasap→Toý fork proves the stack reuses. Remaining test is whether a *shared package* (vs fork) holds; decide when app #3 starts, from the hasap+Toý intersection. |
| Season-onset miss for full GTM | Soft launch Aug 2026 seeds brand; full GTM backward-planned from autumn 2027. |

---

## Naming note

*Toý depderi* completes the family: **Tikinçi depderi, Saglyk depderi, Toý depderi** — three notebooks, one house, each named after the paper object it replaces. *Your family's notebooks, made safe.*

---

## Next steps

- [ ] Manual local-app check (IMO channels, local APK stores)
- [ ] Glance at 1–2 real gift notebooks → lock `gift_received`/`gift_given`/`gift_item` columns, the common item-type vocabulary for the one-tap chips, + same-name convention
- [ ] Fork `hasap_depderi` into a new Toý repo; strip Supabase/auth (9 files); confirm it builds offline
- [ ] Re-tune entitlements/`free_limits` for Toý (unlimited guests + ledger free)
- [ ] Confirm NotoSans (already bundled) renders Turkmen Latin + Russian on a real card mock — font task likely already done
- [ ] Recruit 1–2 real families for the August pilot + leading-indicator instrumentation
- [ ] Confirm autumn-2027 high-season window for the full-GTM backward plan

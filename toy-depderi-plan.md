# Toý depderi — Turkmen Wedding Planner
## Project plan v1

**One-line:** An offline, no-account planner for the Turkmen toý — the traditional event sequence, guest lists, budget, and the gift ledger — in Turkmen and Russian.

**Framing:** Of the three portfolio apps this is the highest ceiling and the highest design risk. The code is moderate (it's ledgers again); the hard part is the cultural model. A Western wedding planner assumes one couple, one ceremony, one budget, a registry. A toý is multi-day, run by two families with separate events and separate economics, planned largely by mothers and sisters, with reciprocity obligations that long outlive the wedding. Get that model wrong and the app is a translated MyWed — politely ignored. Get it right and there is nothing like it anywhere.

**Portfolio role:** Reach and brand app. Effort 6/10, payoff 8/10. Every user is at the most socially-networked moment of their life; the app's artifacts (invitations, schedules, seating) circulate through exactly the family chats that decide what gets installed next.

**The retention insight that reframes the whole product:** a wedding planner's users normally churn after one wedding. But Turkmen families keep **multi-decade reciprocity records** — who gave what at our toý, what we must give at theirs. That gift ledger (sowgat/serpaý bookkeeping) is currently a paper notebook consulted for years every time the family attends someone else's toý. Build it properly and the app converts from a 6-month planning tool into a **permanent household record** — opened at every wedding the family ever attends again. The toý is the acquisition event; the ledger is the retention product.

---

## Competitive position

- **Global:** mature and irrelevant in the right way — MyWed (3M+ couples, 11 languages, none Turkmen), Zola, WeddingWire. All cloud-synced, single-ceremony, registry-centric, vendor-marketplace business models that cannot exist in this market.
- **Local:** none surfaced (standard 10-minute manual check of IMO channels and local APK stores before building).
- **The gap:** cultural-structural, the durable kind. Two-family architecture, multi-event sequence, gift reciprocity, offline phone-passing usage — no global player will ever model this, and the mismatch isn't fixable by translation.
- **AI resistance:** high. Planning state, not information. A chatbot can draft a checklist once; it cannot *be* the living guest list two families pass a phone over, and it has no idea what a gelin toý guest list looks like anyway.

---

## Phase 0 — Cultural model research (2–3 days, the project's foundation)

This phase is to the toý planner what the exam-format check was to PDD. Interview:

1. **Two or three recently-married families** — ideally the mothers, who actually ran the planning. Map the real event sequence they executed (regional variation expected: Ahal vs Mary vs Daşoguz differ), who paid for what on which side, how guest lists were divided, and what their paper notebooks contained.
2. **One toý mekany / restaurant manager** — booking norms, typical guest counts, deposit structure, the planning timeline from booking to event.
3. **Ask to see a gift notebook.** The columns that families actually keep (name, relation, what was given, at which event) define the ledger schema. Do not invent this.

Deliverables: the default event-sequence template(s) by region, the default budget categories, the gift-ledger schema, and the honest answer to who holds the phone (expected: one matriarch per family side — design for one device per side, not for sync).

---

## Product scope

### The event sequence (the spine)
A toý is a *sequence*, not a date: gudaçylyk and agreement stages, nika, the bride's-side and groom's-side events, and the follow-on visits — each with its own date, venue, guest list, and costs. v1 ships editable sequence templates from Phase 0; every event is optional, renamable, and reorderable, because every family's sequence differs and the app must never lecture a family on what their toý should contain.

### Guest lists, per event, per side
- Guests belong to the family side that invited them; each guest is invited to specific events (the gelin toý list ≠ the nika list).
- Invitation tracking: invited → confirmed → attended. Headcount-by-event is the number the restaurant asks for — make it the loudest screen.
- Seating: simple table-number assignment, no floor-plan editor (cut).

### Budget
- Per-event and whole-toý views; planned vs actual; payments/deposits to vendors reuse the ledger payments model verbatim.
- **Sensitivity by design:** ship neutral default categories (venue, food, clothing, gifts, music, transport...) and free custom categories. Families who track galyň-adjacent costs will add and name them in their own words. The app never names them first — that single design choice keeps the app tasteful across every family's norms and every regional difference.

### The gift ledger (the permanent product)
- Incoming: who gave what (money amount or item) at which event — entered during/after the toý, often from the paper notes taken at the door.
- Outgoing: what we gave at others' toýs, logged over the years.
- The killer view: search a family name → full giving history both directions → "what is appropriate when we attend their son's toý next month." This is the screen that keeps the app installed for a decade.
- Privacy posture identical to the rest of the portfolio and especially resonant here: these records are intensely private; **no account, no cloud, never leaves the phone** — plus the standard one-tap backup to the family's own IMO saved messages.

### Share artifacts (the viral layer)
- **Invitation cards:** occasion-styled image with names, date, venue — elegant Turkmen typography, watermarked. This is the gutlag-card engine pointed at its highest-value occasion; if the gutlag app ships first, the template system is shared code.
- Event-day schedule cards and per-event headcount summaries for the family group chat.

### Task checklist
Keyed to the sequence with relative deadlines ("book toý mekany 3 months before," "order köýnek 6 weeks before" — defaults from Phase 0), assignable to named family members, shareable as a checklist card to the chat. No accounts, no sync — assignment is a label, coordination stays in IMO where it already lives.

### Explicitly cut from v1
Vendor marketplace, RSVP links/web invitations, cloud sync between the two families' phones, floor-plan seating editor, photo galleries, honeymoon/registry anything. Two-device sync is the most-requested feature you must resist: it drags in accounts and a backend and kills the architecture; the two sides plan separately in reality anyway, and share artifacts cover the coordination that actually happens.

---

## Engineering

**Reused:** the entire Flutter + Drift offline pattern; payments model (vendor deposits = receivables inverted); backup/restore; dual TK/RU labels; activation system; card-image generation (shared with gutlag/tailor order cards).

**New:** sequence-template engine (a sibling of the tailor measurement templates); guest×event matrix UX at family scale — this is the one real UX problem: 300 guests assigned across 4 events must stay fast on a cheap phone held by a 50-year-old, so list performance, search-first entry, and bulk actions ("invite this whole household to both events") deserve a deliberate design week; contact-import as entry accelerator (local contacts permission only, never uploaded).

**Speed target:** add a household of guests to two events in **under 20 seconds**. The paper notebook is the benchmark, as always.

---

## Pricing

Free core generous enough for a modest toý: full sequence, budget, gift ledger, guest list to ~100, basic invitation templates. One-time unlock: unlimited guests, premium invitation/typography packs, multi-toý archive (planning the second child's wedding next to the first's records), styled exports. Anchor the price against a single restaurant place-setting — invisible inside a toý budget. The diaspora plays differently here: Istanbul/Moscow Turkmens fly home for weddings and plan remotely; they have Play Billing and a sharper need for the organizational layer.

Honest expectation: monetization is mid — better than the health tracker (a toý is the one moment families spend freely) but the app's real payment is brand reach.

---

## Distribution & timing

1. **Toý mekanys and restaurants** — every wedding passes through a booking conversation; a manager who says "families use this for the guest count" is the chokepoint figure. The headcount-by-event screen is built to be shown across that desk.
2. **Wedding services cluster:** photographers/videographers, musicians, bridal/fabric shops (overlapping the tailor app's channel — cross-promote: every köýnek order is a wedding signal), gold shops.
3. **The invitation cards** carry the watermark into every invited household.
4. **Seasonality is strategy:** weddings cluster in autumn and avoid fasting months — launch 2–3 months before the high season so the planning window catches it. Work backward from that date; it's the only real deadline in the portfolio.

Soft launch: one or two families from Phase 0 planning a real toý — nothing else counts as a pilot.

---

## Risks

| Risk | Mitigation |
|---|---|
| Cultural model wrong (fatal) | Phase 0 is the project; templates editable everywhere; the app never names sensitive categories first; regional templates rather than one "correct" sequence |
| Guest-matrix UX too slow on cheap phones | The dedicated design week; search-first entry; household bulk actions; 20-second target |
| Two-family sync demand | Resist; share artifacts instead; revisit only if the market screams post-launch |
| Galyň/economics sensitivity | Custom categories named by users, neutral defaults, no editorial anywhere |
| Churn after the wedding | The gift ledger is the answer — market it as "the family's toý record," not a planning utility |
| Seasonal launch miss | Backward-plan from wedding season; if the window is missed, ship to the next one rather than launching into the quiet months |

---

## Sequencing

| When | What |
|---|---|
| Days 1–3 | Family + venue interviews; gift-notebook study; manual local-competition check |
| Week 1 | Schema (events, guests, guest×event, budget, gifts) on the ledger skeleton; sequence templates |
| Week 2 | Guest-matrix UX week — the make-or-break screen |
| Week 3 | Budget, payments, gift ledger, search-by-family view |
| Week 4 | Invitation/schedule cards, backup, TK/RU polish, activation |
| Weeks 5–6 | Pilot with a real family planning a real toý |
| Launch | 2–3 months before wedding high season, via venues + wedding-services cluster |

---

## Naming note

*Toý depderi* completes the family: Tikinçi depderi, Saglyk depderi, Toý depderi — three notebooks, one house, each named after the paper object it replaces. The brand story writes itself: *your family's notebooks, made safe.*

## Next steps

- [ ] Manual local-app check (IMO channels, local APK stores)
- [ ] Recruit 2–3 recently-married families + one venue manager for Phase 0
- [ ] Photograph a real gift notebook (with permission) — it is the schema
- [ ] Confirm regional sequence variants worth shipping as templates
- [ ] Pin the wedding-season launch date and backward-plan

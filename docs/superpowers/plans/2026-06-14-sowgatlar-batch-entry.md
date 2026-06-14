# Sowgatlar Batch Gift Entry Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the one-at-a-time `AddGiftSheet` with a full-screen sequential "batch" flow where a sticky header holds the constant context and a lean per-row form commits each gift instantly into a growing session list.

**Architecture:** Pure name-matching helpers (`person_match.dart`) + two new `GiftDao` queries (`softDeleteGift`, `recentItemTypes`) + a `StateNotifier` controller holding the sticky context and this-session entries + a presentation-only `BatchGiftScreen`. No schema change — reuses existing `gifts` / `gift_items` columns.

**Tech Stack:** Flutter, Drift (SQLite), Riverpod (`StateNotifier`/`StateNotifierProvider`), `flutter_gen` l10n (TK template + RU), `flutter_test`.

---

## Conventions (read once)

- Run a single test file: `flutter test test/path/file_test.dart`
- Turkmen UI terms (glossary): person = **Şahs**, save = **Ýatda sakla**, delete = **Poz**.
- l10n: edit `lib/core/localization/l10n/app_tk.arb` (template) + `app_ru.arb`, then run `flutter gen-l10n`. Generated files under `lib/core/localization/` are committed. Access in widgets via `AppLocalizations.of(context)!` (import `package:toy_depderi/core/localization/l10n.dart`).
- In-memory test DB `AppDatabase.forTesting(NativeDatabase.memory())` **seeds** the default household (`hh-default`) and toý (`toy-default`, events `evt-gudacylyk/evt-nika/evt-gelin-toyy/evt-oglan-oyi`).
- Commit after each task. End commit messages with:
  `Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>`

## File Structure

- **Modify** `lib/features/gifts/data/gift_dao.dart` — add `softDeleteGift`, `recentItemTypes`.
- **Create** `lib/features/gifts/presentation/person_match.dart` — pure `exactMatch` / `likelyDuplicate`.
- **Create** `lib/features/gifts/presentation/batch_gift_controller.dart` — `BatchEntry`, `BatchGiftState`, `BatchGiftController`, `batchGiftControllerProvider`.
- **Create** `lib/features/gifts/presentation/batch_gift_screen.dart` — the UI.
- **Modify** `lib/features/gifts/presentation/sowgatlar_screen.dart` — FAB pushes `BatchGiftScreen`; drop `AddGiftSheet` usage.
- **Delete** `lib/features/gifts/presentation/add_gift_sheet.dart`.
- **Modify** `lib/core/localization/l10n/app_tk.arb` + `app_ru.arb` — new keys.
- **Test (create)** `test/features/gifts/person_match_test.dart`, `test/features/gifts/batch_gift_controller_test.dart`.
- **Test (modify)** `test/features/gifts/gift_dao_test.dart` — add 2 DAO tests.

---

## Task 1: `GiftDao.softDeleteGift`

**Files:**
- Modify: `lib/features/gifts/data/gift_dao.dart`
- Test: `test/features/gifts/gift_dao_test.dart`

- [ ] **Step 1: Write the failing test** — append inside the existing `main()` in `test/features/gifts/gift_dao_test.dart` (before the closing `}`):

```dart
  test('softDeleteGift removes the gift from the ledger', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Nury aga');
    final giftId = await gifts.addGift(
      personId: personId,
      direction: 'received',
      cashAmount: 100000,
      date: DateTime(2026, 10, 18),
    );

    expect((await gifts.watchRecentGifts('received').first).length, 1);

    await gifts.softDeleteGift(giftId);

    expect((await gifts.watchRecentGifts('received').first), isEmpty);
    expect((await gifts.watchPersonGifts(personId).first), isEmpty);
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/gifts/gift_dao_test.dart`
Expected: FAIL — `The method 'softDeleteGift' isn't defined for the type 'GiftDao'`.

- [ ] **Step 3: Write minimal implementation** — add this method to `GiftDao` in `lib/features/gifts/data/gift_dao.dart` (after `addGift`):

```dart
  /// Soft-deletes a gift (drops it from every ledger query). Used by batch
  /// entry's undo and any future delete affordance.
  Future<void> softDeleteGift(String id) async {
    await (_db.update(_db.gifts)..where((g) => g.id.equals(id))).write(
      GiftsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/gifts/gift_dao_test.dart`
Expected: PASS (all tests in the file).

- [ ] **Step 5: Commit**

```bash
git add lib/features/gifts/data/gift_dao.dart test/features/gifts/gift_dao_test.dart
git commit -m "feat(gifts): GiftDao.softDeleteGift

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>"
```

---

## Task 2: `GiftDao.recentItemTypes`

**Files:**
- Modify: `lib/features/gifts/data/gift_dao.dart`
- Test: `test/features/gifts/gift_dao_test.dart`

- [ ] **Step 1: Write the failing test** — append inside `main()` in `test/features/gifts/gift_dao_test.dart`:

```dart
  test('recentItemTypes returns distinct types, most-recent first', () async {
    final personId =
        await guests.addPerson(householdId: 'hh-default', fullName: 'Hojam aga');

    expect(await gifts.recentItemTypes(), isEmpty);

    await gifts.addGift(
      personId: personId,
      direction: 'received',
      date: DateTime(2026, 10, 18),
      items: const [(type: 'serwiz', qty: 1), (type: 'haly', qty: 1)],
    );
    await gifts.addGift(
      personId: personId,
      direction: 'received',
      date: DateTime(2026, 10, 19),
      items: const [(type: 'çäýnek', qty: 1), (type: 'serwiz', qty: 1)],
    );

    final types = await gifts.recentItemTypes();
    // newest insert first, de-duplicated
    expect(types.first, 'çäýnek');
    expect(types.contains('serwiz'), isTrue);
    expect(types.contains('haly'), isTrue);
    expect(types.length, 3);
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/gifts/gift_dao_test.dart`
Expected: FAIL — `The method 'recentItemTypes' isn't defined`.

- [ ] **Step 3: Write minimal implementation** — add to `GiftDao`:

```dart
  /// Distinct gift item types the user has entered before, most-recent first.
  /// Feeds the "recently used" chip tier in batch entry. Dart-side distinct so
  /// it stays simple and DB-agnostic.
  Future<List<String>> recentItemTypes({int limit = 12}) async {
    final rows = await (_db.select(_db.giftItems)
          ..orderBy([
            (i) =>
                OrderingTerm(expression: i.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
    final seen = <String>{};
    final out = <String>[];
    for (final r in rows) {
      if (seen.add(r.itemType)) out.add(r.itemType);
      if (out.length >= limit) break;
    }
    return out;
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/gifts/gift_dao_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/gifts/data/gift_dao.dart test/features/gifts/gift_dao_test.dart
git commit -m "feat(gifts): GiftDao.recentItemTypes for chip suggestions

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>"
```

---

## Task 3: `person_match.dart` pure helpers

**Files:**
- Create: `lib/features/gifts/presentation/person_match.dart`
- Test: `test/features/gifts/person_match_test.dart`

- [ ] **Step 1: Write the failing test** — create `test/features/gifts/person_match_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/gifts/presentation/person_match.dart';

PersonRow _person(String id, String name) => PersonRow(
      id: id,
      householdId: 'hh-default',
      fullName: name,
      relation: null,
      phone: null,
      note: null,
      isDeleted: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  final people = [
    _person('p1', 'Döwlet aga'),
    _person('p2', 'Maýa daýza'),
  ];

  test('exactMatch ignores case and surrounding whitespace', () {
    expect(exactMatch('  döwlet aga ', people)?.id, 'p1');
  });

  test('exactMatch returns null when nothing equals', () {
    expect(exactMatch('Serdar', people), isNull);
  });

  test('exactMatch returns null for empty input', () {
    expect(exactMatch('   ', people), isNull);
  });

  test('likelyDuplicate flags a substring near-match', () {
    expect(likelyDuplicate('döwlet', people)?.id, 'p1');
  });

  test('likelyDuplicate returns null when an exact match exists', () {
    expect(likelyDuplicate('Döwlet aga', people), isNull);
  });

  test('likelyDuplicate returns null for too-short or unrelated input', () {
    expect(likelyDuplicate('a', people), isNull);
    expect(likelyDuplicate('Bibijan', people), isNull);
  });
}
```

> NOTE: `PersonRow` field list above must match the generated data class. If it differs, open `lib/core/database/app_database.g.dart`, find `class PersonRow`, and copy its constructor's named params. Adjust the `_person` helper accordingly — the test only depends on `id`, `fullName`, `householdId`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/gifts/person_match_test.dart`
Expected: FAIL — `Target of URI doesn't exist: '.../person_match.dart'`.

- [ ] **Step 3: Write minimal implementation** — create `lib/features/gifts/presentation/person_match.dart`:

```dart
import 'package:toy_depderi/core/database/app_database.dart';

String _norm(String s) => s.trim().toLowerCase();

/// The existing person whose name equals [name] (trimmed, case-insensitive),
/// or null. A non-null result means "this is a pick, not a new person".
PersonRow? exactMatch(String name, List<PersonRow> people) {
  final n = _norm(name);
  if (n.isEmpty) return null;
  for (final p in people) {
    if (_norm(p.fullName) == n) return p;
  }
  return null;
}

/// An existing person who is a probable duplicate of an unmatched typed [name]
/// — case-insensitive substring either direction. Null when there is an exact
/// match (that's a pick), when input is < 2 chars, or when nothing is close.
PersonRow? likelyDuplicate(String name, List<PersonRow> people) {
  final n = _norm(name);
  if (n.length < 2) return null;
  if (exactMatch(name, people) != null) return null;
  for (final p in people) {
    final pn = _norm(p.fullName);
    if (pn.contains(n) || n.contains(pn)) return p;
  }
  return null;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/gifts/person_match_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/gifts/presentation/person_match.dart test/features/gifts/person_match_test.dart
git commit -m "feat(gifts): pure person_match helpers (exact + likely-duplicate)

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>"
```

---

## Task 4: `BatchGiftController` + state + provider

**Files:**
- Create: `lib/features/gifts/presentation/batch_gift_controller.dart`
- Test: `test/features/gifts/batch_gift_controller_test.dart`

- [ ] **Step 1: Write the failing test** — create `test/features/gifts/batch_gift_controller_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';
import 'package:toy_depderi/features/gifts/presentation/batch_gift_controller.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    addTearDown(container.dispose);
    // Ensure the seed (household + toý) is loaded before committing.
    await container.read(activeToyProvider.future);
  });

  BatchGiftController controller() =>
      container.read(batchGiftControllerProvider('received').notifier);

  test('commit auto-creates a new person and records the gift', () async {
    final c = controller();
    c.setEventId('evt-nika');
    await c.commit(
      personId: null,
      name: 'Täze Myhman',
      cashAmount: 50000,
      items: const [],
    );

    final state = container.read(batchGiftControllerProvider('received'));
    expect(state.session.length, 1);
    expect(state.session.first.personName, 'Täze Myhman');

    final ledger = await container.read(giftDaoProvider).watchRecentGifts('received').first;
    expect(ledger.length, 1);
    expect(ledger.single.gift.eventId, 'evt-nika');
    expect(ledger.single.gift.cashAmount, 50000);
  });

  test('commit reuses an existing personId without creating a duplicate',
      () async {
    final c = controller();
    final pid = await container
        .read(guestDaoProvider)
        .addPerson(householdId: 'hh-default', fullName: 'Bar Bolan');
    await c.commit(
      personId: pid,
      name: 'Bar Bolan',
      cashAmount: 10000,
      items: const [(type: 'haly', qty: 1)],
    );

    final people = await container.read(guestDaoProvider).watchPeople('hh-default').first;
    expect(people.where((p) => p.fullName == 'Bar Bolan').length, 1);
  });

  test('tally sums per currency and undo soft-deletes', () async {
    final c = controller();
    await c.commit(personId: null, name: 'A', cashAmount: 30000, items: const []);
    await c.commit(personId: null, name: 'B', cashAmount: 20000, items: const []);

    var state = container.read(batchGiftControllerProvider('received'));
    expect(state.count, 2);
    expect(state.totalsByCurrency['TMT'], 50000);

    final firstId = state.session.last.giftId; // 'A' (oldest)
    await c.undo(firstId);

    state = container.read(batchGiftControllerProvider('received'));
    expect(state.count, 1);
    expect(state.totalsByCurrency['TMT'], 20000);
    final ledger = await container.read(giftDaoProvider).watchRecentGifts('received').first;
    expect(ledger.length, 1);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/gifts/batch_gift_controller_test.dart`
Expected: FAIL — `Target of URI doesn't exist: '.../batch_gift_controller.dart'`.

- [ ] **Step 3: Write minimal implementation** — create `lib/features/gifts/presentation/batch_gift_controller.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// One gift committed during this batch session (lightweight, display-only —
/// avoids re-querying or hand-building a drift row).
class BatchEntry {
  final String giftId;
  final String personName;
  final int cashAmount;
  final String currency;
  final List<String> itemLabels;
  const BatchEntry({
    required this.giftId,
    required this.personName,
    required this.cashAmount,
    required this.currency,
    required this.itemLabels,
  });
}

/// Sticky context for the batch + the entries added so far. `session` is newest
/// first.
class BatchGiftState {
  final String direction; // 'received' | 'given'
  final String? eventId; // received: linked toý event
  final String occasion; // given: free-text occasion
  final DateTime date;
  final String currency; // 'TMT' | 'USD'
  final List<BatchEntry> session;

  const BatchGiftState({
    required this.direction,
    required this.eventId,
    required this.occasion,
    required this.date,
    required this.currency,
    required this.session,
  });

  int get count => session.length;

  Map<String, int> get totalsByCurrency {
    final totals = <String, int>{};
    for (final e in session) {
      if (e.cashAmount == 0) continue;
      totals[e.currency] = (totals[e.currency] ?? 0) + e.cashAmount;
    }
    return totals;
  }

  BatchGiftState copyWith({
    String? direction,
    Object? eventId = _unset,
    String? occasion,
    DateTime? date,
    String? currency,
    List<BatchEntry>? session,
  }) {
    return BatchGiftState(
      direction: direction ?? this.direction,
      eventId: eventId == _unset ? this.eventId : eventId as String?,
      occasion: occasion ?? this.occasion,
      date: date ?? this.date,
      currency: currency ?? this.currency,
      session: session ?? this.session,
    );
  }
}

const _unset = Object();

class BatchGiftController extends StateNotifier<BatchGiftState> {
  final Ref _ref;
  BatchGiftController(this._ref, String initialDirection)
      : super(BatchGiftState(
          direction: initialDirection,
          eventId: null,
          occasion: '',
          date: DateTime.now(),
          currency: 'TMT',
          session: const [],
        ));

  void setDirection(String d) => state = state.copyWith(direction: d);
  void setEventId(String? id) => state = state.copyWith(eventId: id);
  void setOccasion(String o) => state = state.copyWith(occasion: o);
  void setDate(DateTime d) => state = state.copyWith(date: d);
  void setCurrency(String c) => state = state.copyWith(currency: c);

  /// Resolves the person (existing [personId] or auto-created from [name]),
  /// writes the gift with the current sticky context, and prepends it to the
  /// session list. No-op if there is no active household or the name is blank.
  Future<void> commit({
    required String? personId,
    required String name,
    required int cashAmount,
    required List<GiftItemInput> items,
  }) async {
    final trimmed = name.trim();
    if (personId == null && trimmed.isEmpty) return;

    final toy = _ref.read(activeToyProvider).valueOrNull;
    final householdId = toy?.householdId;
    if (householdId == null) return;

    final guests = _ref.read(guestDaoProvider);
    final gifts = _ref.read(giftDaoProvider);

    final resolvedId = personId ??
        await guests.addPerson(householdId: householdId, fullName: trimmed);

    final isReceived = state.direction == 'received';
    final giftId = await gifts.addGift(
      personId: resolvedId,
      direction: state.direction,
      eventId: isReceived ? state.eventId : null,
      occasion:
          !isReceived && state.occasion.trim().isNotEmpty ? state.occasion.trim() : null,
      cashAmount: cashAmount,
      currency: state.currency,
      date: state.date,
      items: items,
    );

    final entry = BatchEntry(
      giftId: giftId,
      personName: trimmed.isNotEmpty ? trimmed : name,
      cashAmount: cashAmount,
      currency: state.currency,
      itemLabels: [
        for (final i in items) i.qty > 1 ? '${i.qty} ${i.type}' : i.type,
      ],
    );
    state = state.copyWith(session: [entry, ...state.session]);
  }

  /// Soft-deletes a committed gift and drops it from the session list.
  Future<void> undo(String giftId) async {
    await _ref.read(giftDaoProvider).softDeleteGift(giftId);
    state = state.copyWith(
      session: state.session.where((e) => e.giftId != giftId).toList(),
    );
  }
}

/// Fresh controller per batch session, seeded with the tab's current direction.
final batchGiftControllerProvider = StateNotifierProvider.autoDispose
    .family<BatchGiftController, BatchGiftState, String>(
  (ref, initialDirection) => BatchGiftController(ref, initialDirection),
);
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/gifts/batch_gift_controller_test.dart`
Expected: PASS (3 tests).

- [ ] **Step 5: Commit**

```bash
git add lib/features/gifts/presentation/batch_gift_controller.dart test/features/gifts/batch_gift_controller_test.dart
git commit -m "feat(gifts): BatchGiftController — sticky context + session list + undo

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>"
```

---

## Task 5: l10n strings (TK + RU)

**Files:**
- Modify: `lib/core/localization/l10n/app_tk.arb`
- Modify: `lib/core/localization/l10n/app_ru.arb`

- [ ] **Step 1: Add keys to the TK template** — insert these key/value pairs into `lib/core/localization/l10n/app_tk.arb` (before the closing `}`; add a comma to the current last entry). Keep one `@key` metadata block for the placeholder string:

```json
  "batchTitleReceived": "Alnan sowgatlar",
  "batchTitleGiven": "Berlen sowgatlar",
  "batchDirReceived": "Alnan",
  "batchDirGiven": "Berlen",
  "batchEvent": "Çäre",
  "batchOccasion": "Sebäp (kimiň toýy…)",
  "batchDate": "Sene",
  "batchPerson": "Şahs",
  "batchCash": "Pul",
  "batchItems": "Zatlar",
  "batchAddCustomItem": "+ başga",
  "batchNewPerson": "täze şahs dörediler",
  "batchDuplicateWarn": "Meňzeş şahs bar: {name}",
  "@batchDuplicateWarn": {
    "placeholders": { "name": { "type": "String" } }
  },
  "batchSave": "Ýatda sakla",
  "batchSessionEmpty": "Entek goşulmady",
  "batchUndo": "Poz",
  "batchTally": "{count} sowgat",
  "@batchTally": {
    "placeholders": { "count": { "type": "int" } }
  }
```

- [ ] **Step 2: Add the same keys to RU** — insert into `lib/core/localization/l10n/app_ru.arb` (values translated; the `@`-metadata blocks live only in the template, so RU gets values only):

```json
  "batchTitleReceived": "Полученные подарки",
  "batchTitleGiven": "Подаренные подарки",
  "batchDirReceived": "Получено",
  "batchDirGiven": "Подарено",
  "batchEvent": "Событие",
  "batchOccasion": "Повод (чья свадьба…)",
  "batchDate": "Дата",
  "batchPerson": "Человек",
  "batchCash": "Деньги",
  "batchItems": "Вещи",
  "batchAddCustomItem": "+ другое",
  "batchNewPerson": "будет создан новый человек",
  "batchDuplicateWarn": "Похожий человек: {name}",
  "batchSave": "Сохранить",
  "batchSessionEmpty": "Пока ничего не добавлено",
  "batchUndo": "Удалить",
  "batchTally": "{count} подарков"
```

- [ ] **Step 3: Generate localizations**

Run: `flutter gen-l10n`
Expected: no errors; `lib/core/localization/app_localizations*.dart` regenerated.

- [ ] **Step 4: Sanity-compile**

Run: `flutter analyze lib/core/localization`
Expected: no new errors.

- [ ] **Step 5: Commit**

```bash
git add lib/core/localization
git commit -m "i18n(gifts): batch-entry strings (TK+RU)

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>"
```

---

## Task 6: `BatchGiftScreen` + wire FAB + delete `AddGiftSheet`

**Files:**
- Create: `lib/features/gifts/presentation/batch_gift_screen.dart`
- Modify: `lib/features/gifts/presentation/sowgatlar_screen.dart`
- Delete: `lib/features/gifts/presentation/add_gift_sheet.dart`

- [ ] **Step 1: Create the screen** — `lib/features/gifts/presentation/batch_gift_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/gifts/presentation/batch_gift_controller.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/gifts/presentation/person_match.dart';
import 'package:toy_depderi/features/guests/presentation/guest_providers.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

const _itemPresets = ['haly', 'altyn', 'lybas', 'janly'];

/// Full-screen sequential gift entry. Sticky header (direction-aware occasion +
/// date + currency) over a lean per-row form that commits each gift instantly
/// into a growing session list.
class BatchGiftScreen extends ConsumerStatefulWidget {
  final String initialDirection;
  const BatchGiftScreen({super.key, required this.initialDirection});

  @override
  ConsumerState<BatchGiftScreen> createState() => _BatchGiftScreenState();
}

class _BatchGiftScreenState extends ConsumerState<BatchGiftScreen> {
  late final _provider = batchGiftControllerProvider(widget.initialDirection);

  final _nameCtrl = TextEditingController();
  final _cashCtrl = TextEditingController();
  final _occasionCtrl = TextEditingController();
  final _personFocus = FocusNode();
  String? _selectedPersonId;
  final _items = <String>{};
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cashCtrl.dispose();
    _occasionCtrl.dispose();
    _personFocus.dispose();
    super.dispose();
  }

  int _parseCash() {
    final raw = _cashCtrl.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) return 0;
    return ((double.tryParse(raw) ?? 0) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(_provider);
    final ctrl = ref.read(_provider.notifier);
    final people = ref.watch(peopleProvider).valueOrNull ?? const [];
    final events = ref.watch(toyEventsProvider).valueOrNull ?? const [];
    final recentTypes = ref.watch(recentItemTypesProvider).valueOrNull ?? const [];
    final isReceived = state.direction == 'received';

    final typed = _nameCtrl.text.trim();
    final dup = _selectedPersonId == null ? likelyDuplicate(typed, people) : null;
    final willCreate = _selectedPersonId == null &&
        typed.isNotEmpty &&
        exactMatch(typed, people) == null;

    final extraChips =
        recentTypes.where((t) => !_itemPresets.contains(t)).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(
        title: Text(isReceived ? l10n.batchTitleReceived : l10n.batchTitleGiven),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Sticky header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'received', label: Text(l10n.batchDirReceived)),
                      ButtonSegment(value: 'given', label: Text(l10n.batchDirGiven)),
                    ],
                    selected: {state.direction},
                    onSelectionChanged: (s) => ctrl.setDirection(s.first),
                  ),
                  const SizedBox(height: 10),
                  if (isReceived)
                    DropdownButtonFormField<String>(
                      initialValue: state.eventId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.batchEvent,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        for (final e in events)
                          DropdownMenuItem(value: e.event.id, child: Text(e.event.name)),
                      ],
                      onChanged: ctrl.setEventId,
                    )
                  else
                    TextField(
                      controller: _occasionCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.batchOccasion,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: ctrl.setOccasion,
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(ctrl, state.date),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.batchDate,
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                            child: Text(DateFormat('d MMM yyyy').format(state.date)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ToggleButtons(
                        isSelected: [state.currency == 'TMT', state.currency == 'USD'],
                        borderRadius: BorderRadius.circular(8),
                        constraints: const BoxConstraints(minHeight: 48, minWidth: 52),
                        onPressed: (i) => ctrl.setCurrency(i == 0 ? 'TMT' : 'USD'),
                        children: const [Text('TMT'), Text('USD')],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Per-row add ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    focusNode: _personFocus,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.batchPerson,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() => _selectedPersonId = null),
                  ),
                  // Typeahead suggestions (max 3) when typing an unselected name.
                  if (typed.isNotEmpty && _selectedPersonId == null)
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final p in people
                            .where((p) => p.fullName
                                .toLowerCase()
                                .contains(typed.toLowerCase()))
                            .take(3))
                          ActionChip(
                            label: Text(p.fullName),
                            onPressed: () => setState(() {
                              _selectedPersonId = p.id;
                              _nameCtrl.text = p.fullName;
                            }),
                          ),
                      ],
                    ),
                  if (dup != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.batchDuplicateWarn(dup.fullName),
                        style: const TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  if (willCreate)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Chip(
                        label: Text(l10n.batchNewPerson),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: AppColors.surfaceSoft,
                      ),
                    ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _cashCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.batchCash,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 0,
                    children: [
                      for (final item in [..._itemPresets, ...extraChips])
                        FilterChip(
                          label: Text(item),
                          selected: _items.contains(item),
                          onSelected: (sel) => setState(() {
                            sel ? _items.add(item) : _items.remove(item);
                          }),
                        ),
                      ActionChip(
                        label: Text(l10n.batchAddCustomItem),
                        onPressed: _addCustomItem,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : () => _save(ctrl),
                      child: Text(l10n.batchSave),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Tally + session list ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                _tallyLine(l10n, state),
                style: const TextStyle(fontSize: 12, color: AppColors.text3),
              ),
            ),
            Expanded(
              child: state.session.isEmpty
                  ? Center(
                      child: Text(l10n.batchSessionEmpty,
                          style: const TextStyle(color: AppColors.text3)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: state.session.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final e = state.session[i];
                        return ListTile(
                          dense: true,
                          tileColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(e.personName),
                          subtitle: Text(_entryLine(e)),
                          trailing: IconButton(
                            icon: const Icon(Icons.undo_rounded, size: 20),
                            tooltip: l10n.batchUndo,
                            onPressed: () => ctrl.undo(e.giftId),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _tallyLine(AppLocalizations l10n, BatchGiftState state) {
    final totals = state.totalsByCurrency.entries
        .map((t) => '${(t.value / 100).toStringAsFixed(t.value % 100 == 0 ? 0 : 1)} ${t.key}')
        .join(' · ');
    final count = l10n.batchTally(state.count);
    return totals.isEmpty ? count : '$count · $totals';
  }

  String _entryLine(BatchEntry e) {
    final parts = <String>[
      if (e.cashAmount > 0)
        '${(e.cashAmount / 100).toStringAsFixed(e.cashAmount % 100 == 0 ? 0 : 1)} ${e.currency}',
      ...e.itemLabels,
    ];
    return parts.join(' · ');
  }

  Future<void> _pickDate(BatchGiftController ctrl, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) ctrl.setDate(picked);
  }

  Future<void> _addCustomItem() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    final t = value?.trim() ?? '';
    if (t.isNotEmpty) setState(() => _items.add(t));
  }

  Future<void> _save(BatchGiftController ctrl) async {
    if (_selectedPersonId == null && _nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await ctrl.commit(
        personId: _selectedPersonId,
        name: _nameCtrl.text,
        cashAmount: _parseCash(),
        items: [for (final t in _items) (type: t, qty: 1)],
      );
      _nameCtrl.clear();
      _cashCtrl.clear();
      setState(() {
        _selectedPersonId = null;
        _items.clear();
      });
      _personFocus.requestFocus();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
```

- [ ] **Step 2: Add the `recentItemTypesProvider`** — append to `lib/features/gifts/presentation/gift_providers.dart`:

```dart
/// Distinct item types entered before — the "recently used" chip tier. Re-read
/// when the gift ledger changes so freshly-typed custom types appear.
final recentItemTypesProvider = FutureProvider<List<String>>((ref) {
  ref.watch(recentGiftsProvider); // invalidate when the ledger changes
  return ref.watch(giftDaoProvider).recentItemTypes();
});
```

- [ ] **Step 3: Point the Sowgatlar FAB at the new screen** — in `lib/features/gifts/presentation/sowgatlar_screen.dart`:
  - Replace the import `import 'package:toy_depderi/features/gifts/presentation/add_gift_sheet.dart';` with `import 'package:toy_depderi/features/gifts/presentation/batch_gift_screen.dart';`
  - Replace the entire `_addGift` method body with a push to the full-screen route:

```dart
  void _addGift(String direction) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BatchGiftScreen(initialDirection: direction),
    ));
  }
```

- [ ] **Step 4: Delete the old sheet**

```bash
git rm lib/features/gifts/presentation/add_gift_sheet.dart
```

- [ ] **Step 5: Analyze + run the full suite**

Run: `flutter analyze`
Expected: no errors (warnings about the removed file's former imports must be gone).

Run: `flutter test`
Expected: all tests PASS (existing + the new DAO/helper/controller tests).

- [ ] **Step 6: Manual smoke (real app)**

Run the app, open Sowgatlar → tap "Sowgat goş". Verify: header direction toggle swaps event-picker ↔ occasion field; typing an unknown name shows the "täze şahs dörediler" chip; typing part of an existing name shows the duplicate warning; Ýatda sakla adds a row, clears the form, refocuses Şahs; the tally updates; undo removes the row. Switch to Berlen and confirm the occasion field appears.

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat(gifts): full-screen batch gift entry (make-or-break #2)

Sequential entry — sticky direction-aware header (event/occasion, date,
currency) + lean per-row (şahs typeahead with auto-create + duplicate
warning, cash, preset/recent/custom item chips). Each save commits instantly
into a session list with per-currency tally and undo. Retires AddGiftSheet.

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>"
```

---

## Task 7: Final verification

- [ ] **Step 1: Full suite green**

Run: `flutter test`
Expected: `All tests passed!` (do not pipe to `tail` — that masks the exit code).

- [ ] **Step 2: Analyzer clean**

Run: `flutter analyze`
Expected: `No issues found!`

- [ ] **Step 3: Confirm `AddGiftSheet` is fully gone**

Run: `grep -rn "AddGiftSheet\|add_gift_sheet" lib test`
Expected: no matches.

---

## Spec coverage check

- Hybrid sequential entry, sticky header, growing session list → Tasks 4, 6.
- Direction-aware occasion (received → event picker; given → occasion text) → Task 6 header; controller writes `eventId` vs `occasion` → Task 4 `commit`.
- Şahs typeahead, silent auto-create, "täze şahs dörediler" chip, duplicate warning → Task 3 (logic) + Task 6 (UI).
- Item chips: presets + recently-used + "+ başga" custom → Task 2 (query) + Task 6 (UI) + `recentItemTypesProvider`.
- Per-currency tally + delete/undo → Task 1 (`softDeleteGift`) + Task 4 (`totalsByCurrency`, `undo`).
- Old `AddGiftSheet` retired → Task 6.
- TK+RU strings (Şahs / Ýatda sakla / Poz) → Task 5.
- No schema change → confirmed (reuses existing columns).

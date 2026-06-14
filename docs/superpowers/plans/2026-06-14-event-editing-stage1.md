# Event Editing (Stage 1) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the Toý-tab event sequence editable — add, rename, soft-delete, and reorder events — on top of the existing read-only `ToyDao`.

**Architecture:** Add four write methods to `ToyDao` (TDD against an in-memory Drift DB), then wire them into the existing `ToyScreen` (a Riverpod `ConsumerWidget`) via the existing `toyDaoProvider`. Deletes are soft (`isArchived = true`) — `watchEvents` already filters archived rows, so the live stream removes them automatically. No schema change (that's Stage 2).

**Tech Stack:** Flutter, Drift (SQLite), Riverpod, `uuid`. UI strings stay hardcoded Turkmen (matching every other screen today; l10n is a later Codex pass).

---

## Spec reference

Implements **Stage 1** of `docs/superpowers/specs/2026-06-14-celebration-presets-design.md`
("Event editing on the Toý tab"). Stage 2 (presets + picker + schema) is a separate plan.

## File structure

- **Modify** `lib/features/toy/data/toy_dao.dart` — add `addEvent`, `renameEvent`, `deleteEvent`, `reorderEvents` + a private `_maxSortOrder` helper + `uuid` import.
- **Modify** `test/features/toy/toy_dao_test.dart` — add CRUD tests.
- **Modify** `lib/features/toy/presentation/toy_screen.dart` — add-event sheet, rename dialog, swipe-delete, reorderable list.

The DAO holds all logic and is fully unit-tested. The screen is presentational glue verified by `flutter analyze` + a manual smoke checklist.

---

## Task 1: `ToyDao.addEvent`

**Files:**
- Modify: `lib/features/toy/data/toy_dao.dart`
- Test: `test/features/toy/toy_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Append inside `main()` in `test/features/toy/toy_dao_test.dart`:

```dart
  test('addEvent appends a new event after the seeded sequence', () async {
    final id = await dao.addEvent(toyId: 'toy-default', name: 'Toý baýramy');
    final events = await dao.watchEvents('toy-default').first;
    expect(events.length, 5);
    expect(events.last.event.id, id);
    expect(events.last.event.name, 'Toý baýramy');
    expect(events.last.headcount, 0);
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: FAIL — `The method 'addEvent' isn't defined for the type 'ToyDao'`.

- [ ] **Step 3: Write minimal implementation**

In `lib/features/toy/data/toy_dao.dart`, add the uuid import below the existing imports:

```dart
import 'package:uuid/uuid.dart';
```

Add this constant directly above `class ToyDao`:

```dart
const _uuid = Uuid();
```

Add these methods inside `class ToyDao` (after `_headcount`):

```dart
  /// Adds an event to the end of the toý's sequence. Returns the new id.
  Future<String> addEvent({
    required String toyId,
    required String name,
    String? side,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final nextOrder = await _maxSortOrder(toyId) + 1;
    await _db.into(_db.events).insert(EventsCompanion.insert(
          id: id,
          toyId: toyId,
          name: name,
          side: Value(side),
          sortOrder: Value(nextOrder),
          createdAt: now,
          updatedAt: now,
        ));
    return id;
  }

  Future<int> _maxSortOrder(String toyId) async {
    final maxExp = _db.events.sortOrder.max();
    final query = _db.selectOnly(_db.events)
      ..addColumns([maxExp])
      ..where(_db.events.toyId.equals(toyId));
    final row = await query.getSingleOrNull();
    return row?.read(maxExp) ?? 0;
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: PASS (all tests, including the two pre-existing ones).

- [ ] **Step 5: Commit**

```bash
git add lib/features/toy/data/toy_dao.dart test/features/toy/toy_dao_test.dart
git commit -m "feat(toy): ToyDao.addEvent appends to the event sequence"
```

---

## Task 2: `ToyDao.renameEvent`

**Files:**
- Modify: `lib/features/toy/data/toy_dao.dart`
- Test: `test/features/toy/toy_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Append inside `main()`:

```dart
  test('renameEvent updates the event name', () async {
    await dao.renameEvent('evt-nika', 'Nika toýy');
    final events = await dao.watchEvents('toy-default').first;
    final nika = events.firstWhere((e) => e.event.id == 'evt-nika');
    expect(nika.event.name, 'Nika toýy');
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: FAIL — `The method 'renameEvent' isn't defined for the type 'ToyDao'`.

- [ ] **Step 3: Write minimal implementation**

Add inside `class ToyDao`:

```dart
  /// Renames an event.
  Future<void> renameEvent(String eventId, String name) async {
    await (_db.update(_db.events)..where((e) => e.id.equals(eventId))).write(
      EventsCompanion(name: Value(name), updatedAt: Value(DateTime.now())),
    );
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/toy/data/toy_dao.dart test/features/toy/toy_dao_test.dart
git commit -m "feat(toy): ToyDao.renameEvent"
```

---

## Task 3: `ToyDao.deleteEvent` (soft-archive)

**Files:**
- Modify: `lib/features/toy/data/toy_dao.dart`
- Test: `test/features/toy/toy_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Append inside `main()`:

```dart
  test('deleteEvent archives the event so it leaves the live list', () async {
    await dao.deleteEvent('evt-oglan-oyi');
    final events = await dao.watchEvents('toy-default').first;
    expect(events.any((e) => e.event.id == 'evt-oglan-oyi'), isFalse);
    expect(events.length, 3);
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: FAIL — `The method 'deleteEvent' isn't defined for the type 'ToyDao'`.

- [ ] **Step 3: Write minimal implementation**

Add inside `class ToyDao`:

```dart
  /// Soft-deletes an event by archiving it. `watchEvents` filters archived
  /// rows, so the event leaves the list while its invitations/gifts (which
  /// reference it) stay intact.
  Future<void> deleteEvent(String eventId) async {
    await (_db.update(_db.events)..where((e) => e.id.equals(eventId))).write(
      EventsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/toy/data/toy_dao.dart test/features/toy/toy_dao_test.dart
git commit -m "feat(toy): ToyDao.deleteEvent soft-archives the event"
```

---

## Task 4: `ToyDao.reorderEvents`

**Files:**
- Modify: `lib/features/toy/data/toy_dao.dart`
- Test: `test/features/toy/toy_dao_test.dart`

- [ ] **Step 1: Write the failing test**

Append inside `main()`:

```dart
  test('reorderEvents persists the given order', () async {
    final before = await dao.watchEvents('toy-default').first;
    final ids = before.map((e) => e.event.id).toList();
    final reversed = ids.reversed.toList();
    await dao.reorderEvents(reversed);
    final after = await dao.watchEvents('toy-default').first;
    expect(after.map((e) => e.event.id).toList(), reversed);
  });
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: FAIL — `The method 'reorderEvents' isn't defined for the type 'ToyDao'`.

- [ ] **Step 3: Write minimal implementation**

Add inside `class ToyDao`:

```dart
  /// Persists a new event order. `orderedEventIds` is the full list of event
  /// ids in their desired order; each row's `sortOrder` becomes its index.
  Future<void> reorderEvents(List<String> orderedEventIds) async {
    await _db.transaction(() async {
      final now = DateTime.now();
      for (var i = 0; i < orderedEventIds.length; i++) {
        await (_db.update(_db.events)
              ..where((e) => e.id.equals(orderedEventIds[i])))
            .write(EventsCompanion(sortOrder: Value(i), updatedAt: Value(now)));
      }
    });
  }
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/toy/toy_dao_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/toy/data/toy_dao.dart test/features/toy/toy_dao_test.dart
git commit -m "feat(toy): ToyDao.reorderEvents persists sortOrder"
```

---

## Task 5: Add-event bottom sheet

**Files:**
- Modify: `lib/features/toy/presentation/toy_screen.dart`

- [ ] **Step 1: Add imports**

At the top of `toy_screen.dart`, add below the existing imports:

```dart
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
```

- [ ] **Step 2: Make the "Dabara goş" header open the sheet**

Replace the existing static header block (the `const Row(...)` containing
`'Dabaralar'` and `'Dabara goş'`, currently lines 53–66) with:

```dart
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Dabaralar', style: AppTextStyles.bodyStrong),
                InkWell(
                  onTap: toy == null
                      ? null
                      : () => _openAddSheet(context, ref, toy.id),
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                        SizedBox(width: 4),
                        Text('Dabara goş',
                            style: TextStyle(fontSize: 13, color: AppColors.primary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
```

- [ ] **Step 3: Add the sheet opener + the `_AddEventSheet` widget**

At the end of the file (below `_EventTile`), add:

```dart
void _openAddSheet(BuildContext context, WidgetRef ref, String toyId) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AddEventSheet(toyId: toyId),
  );
}

class _AddEventSheet extends ConsumerStatefulWidget {
  final String toyId;
  const _AddEventSheet({required this.toyId});

  @override
  ConsumerState<_AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends ConsumerState<_AddEventSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    ref.read(toyDaoProvider).addEvent(toyId: widget.toyId, name: name);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Täze dabara', style: AppTextStyles.bodyStrong),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Dabaranyň ady'),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: DialogPrimaryButton(label: 'Goş', onPressed: _save),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Verify it analyzes and runs**

Run: `flutter analyze lib/features/toy/presentation/toy_screen.dart`
Expected: `No issues found!`

Manual smoke check (run the app, Toý tab): tap "Dabara goş" → sheet opens →
type a name → "Goş" → the new event appears at the bottom of the list with
headcount 0.

- [ ] **Step 5: Commit**

```bash
git add lib/features/toy/presentation/toy_screen.dart
git commit -m "feat(toy): add-event bottom sheet on the Toý tab"
```

---

## Task 6: Rename, swipe-delete, and reorder on the event list

**Files:**
- Modify: `lib/features/toy/presentation/toy_screen.dart`

- [ ] **Step 1: Replace the `data:` branch with a reorderable list**

In `build`, replace the `data: (events) { ... }` branch of `eventsAsync.when`
with:

```dart
              data: (events) {
                if (events.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Entek dabara ýok.',
                        style: TextStyle(color: AppColors.text3)),
                  );
                }
                return ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: events.length,
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final ids = events.map((e) => e.event.id).toList();
                    final moved = ids.removeAt(oldIndex);
                    ids.insert(newIndex, moved);
                    ref.read(toyDaoProvider).reorderEvents(ids);
                  },
                  itemBuilder: (context, index) {
                    final e = events[index];
                    return _EventTile(
                      key: ValueKey(e.event.id),
                      item: e,
                      index: index,
                      onTap: () => _renameDialog(context, ref, e.event),
                      onDelete: () => _deleteEvent(context, ref, e),
                    );
                  },
                );
              },
```

- [ ] **Step 2: Replace `_EventTile` with the interactive version**

Replace the entire existing `_EventTile` class with:

```dart
class _EventTile extends StatelessWidget {
  final EventWithHeadcount item;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _EventTile({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final EventRow e = item.event;
    final parts = <String>[
      if (e.scheduledDate != null) DateFormat('d MMM').format(e.scheduledDate!),
      if (e.venue != null && e.venue!.isNotEmpty) e.venue!,
    ];
    final subtitle = parts.join(' · ');

    return Dismissible(
      key: ValueKey('dismiss-${e.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        // Deletion (soft-archive) is handled by onDelete; the stream removes
        // the row, so we always return false to avoid Dismissible removing a
        // widget that is still in the tree.
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.negative,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          child: Row(
            children: [
              const Icon(Icons.circle_outlined, size: 18, color: AppColors.text3),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text)),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.text3)),
                    ],
                  ],
                ),
              ),
              Text('${item.headcount}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2)),
              const SizedBox(width: 8),
              ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle_rounded,
                    size: 20, color: AppColors.text3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Add the rename + delete helpers**

At the end of the file, add:

```dart
Future<void> _renameDialog(
    BuildContext context, WidgetRef ref, EventRow e) async {
  final controller = TextEditingController(text: e.name);
  await showDialog<void>(
    context: context,
    builder: (dctx) => AppDialog(
      title: 'Dabarany üýtget',
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Dabaranyň ady'),
      ),
      actions: [
        DialogSecondaryButton(
          label: 'Goýbolsun',
          onPressed: () => Navigator.of(dctx).pop(),
        ),
        DialogPrimaryButton(
          label: 'Sakla',
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) ref.read(toyDaoProvider).renameEvent(e.id, name);
            Navigator.of(dctx).pop();
          },
        ),
      ],
    ),
  );
}

Future<void> _deleteEvent(
    BuildContext context, WidgetRef ref, EventWithHeadcount e) async {
  if (e.headcount > 0) {
    final ok = await ConfirmationDialog.show(
      context,
      title: 'Dabarany aýyrmak',
      body:
          '«${e.event.name}» dabarasynda ${e.headcount} myhman bar. Ony aýyrmaly?',
      confirmLabel: 'Aýyr',
      cancelLabel: 'Goýbolsun',
      destructive: true,
    );
    if (!ok) return;
  }
  await ref.read(toyDaoProvider).deleteEvent(e.event.id);
}
```

- [ ] **Step 4: Verify it analyzes and runs**

Run: `flutter analyze lib/features/toy/presentation/toy_screen.dart`
Expected: `No issues found!`

Manual smoke check (Toý tab): tap a tile → rename dialog → "Sakla" updates the
name. Swipe a tile with 0 guests left → it disappears. Swipe a tile that has
guests → a confirm dialog appears first. Drag the handle on the right → order
changes and survives leaving/returning to the tab.

- [ ] **Step 5: Commit**

```bash
git add lib/features/toy/presentation/toy_screen.dart
git commit -m "feat(toy): rename, swipe-delete (confirm), and drag-reorder events"
```

---

## Task 7: Full verification

- [ ] **Step 1: Run the whole suite + analyzer**

Run: `flutter test && flutter analyze`
Expected: all tests pass; `No issues found!`

- [ ] **Step 2: Confirm clean tree**

Run: `git status --short`
Expected: empty (everything committed across Tasks 1–6).

---

## Done criteria

- `ToyDao` exposes `addEvent`, `renameEvent`, `deleteEvent`, `reorderEvents`, each unit-tested.
- The Toý tab can add (sheet), rename (dialog), delete (swipe + confirm-when-populated), and reorder (drag handle) events, all persisting via the live stream.
- `flutter test` and `flutter analyze` are green.

## Notes for Stage 2 (not this plan)

- The add/rename sheet currently has **no `side` picker** — `addEvent` accepts an optional `side` but the UI never sets it. Stage 2 adds the bride/groom/joint picker, gated on `celebrationKind == 'wedding'`.
- No schema change here; Stage 2 introduces `celebrationKind` + migration + backup-version bump.

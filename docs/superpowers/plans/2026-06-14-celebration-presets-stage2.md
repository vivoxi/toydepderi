# Celebration Presets (Stage 2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the app from wedding-only into a celebration ledger: a first-launch picker that configures the active toý from one of twelve presets, backed by a new `celebrationKind` column.

**Architecture:** Add a nullable `celebrationKind` column to `Toys` (DB schema v2 + migration). Keep the existing seed exactly as-is (it still seeds the wedding template) so `celebrationKind == null` is the "needs picker" marker — the whole test suite, which depends on the seeded events/categories, stays green. A pure-Dart presets registry drives both the `/setup` picker screen and a `SetupService.applyPreset` that, on a non-wedding pick, swaps the pre-seeded wedding template for the chosen preset's events + categories. A router redirect sends unconfigured toýs to `/setup`.

**Tech Stack:** Flutter, Drift (SQLite + `MigrationStrategy`), Riverpod, go_router, `uuid`. Codegen via `build_runner`. UI strings stay hardcoded Turkmen (l10n is a later Codex pass).

---

## Spec reference

Implements **Stage 2** of `docs/superpowers/specs/2026-06-14-celebration-presets-design.md`.
Stage 1 (editable events) already shipped.

## Key design decision (why the seed is untouched)

The existing `_seedDefaults()` seeds `toy-default` with the 4 wedding events + 7 wedding
budget categories, and ~6 test files depend on those exact ids (`evt-nika`,
`cat-toy-mekany`, …). So we **do not** empty the seed. Instead:

- `celebrationKind` is nullable and the seed leaves it `null`.
- `null` ⇒ the picker gate fires (`/setup`).
- Picking **wedding** just stamps `celebrationKind = 'wedding'` and keeps the seeded
  template. Picking anything else **replaces** the toý's events + categories with the
  preset's, then stamps the kind.

Production users never see the pre-seeded wedding events before choosing, because the
redirect sends them to `/setup` before `/app/home`. Tests that never hit the router keep
seeing the seeded template. Blast radius: only `app_router_test` gains new cases (via an
optional, backward-compatible param).

## File structure

- **Modify** `lib/core/database/app_database.dart` — add `celebrationKind` column, bump `schemaVersion` to 2, add `onUpgrade`.
- **Regenerate** `lib/core/database/app_database.g.dart` — via `build_runner` (committed).
- **Create** `lib/features/setup/domain/celebration_presets.dart` — the registry.
- **Create** `test/features/setup/celebration_presets_test.dart` — registry invariants.
- **Create** `lib/features/setup/data/setup_service.dart` — `applyPreset` + provider.
- **Create** `test/features/setup/setup_service_test.dart` — applyPreset behavior.
- **Create** `lib/features/setup/presentation/setup_screen.dart` — the picker.
- **Modify** `lib/core/routing/app_router.dart` — `/setup` route, redirect, refresh listener.
- **Modify** `test/core/routing/app_router_test.dart` — setup-gate cases.
- **Modify** `lib/core/services/backup_service.dart` — serialize `celebration_kind`, bump `kBackupSchemaVersion`.
- **Modify** `test/core/services/backup_roundtrip_test.dart` — assert it round-trips.

---

## Task 1: `celebrationKind` column + migration to schema v2

**Files:**
- Modify: `lib/core/database/app_database.dart`
- Regenerate: `lib/core/database/app_database.g.dart`
- Test: `test/core/database_test.dart`

- [ ] **Step 1: Add the column to the `Toys` table**

In `lib/core/database/app_database.dart`, in `class Toys extends Table`, add the column
after `endDate` (keep the rest unchanged):

```dart
  DateTimeColumn get endDate => dateTime().nullable()();
  // The chosen celebration preset id (wedding, sunnet, …). Null = not yet
  // configured, which triggers the first-launch picker.
  TextColumn get celebrationKind => text().nullable()();
```

- [ ] **Step 2: Bump the schema version**

Change `int get schemaVersion => 1;` to:

```dart
  @override
  int get schemaVersion => 2;
```

- [ ] **Step 3: Add the `onUpgrade` migration**

In the `MigrationStrategy`, add an `onUpgrade` alongside the existing `onCreate` /
`beforeOpen` (insert it right after the `onCreate` closure):

```dart
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(toys, toys.celebrationKind);
          }
        },
```

- [ ] **Step 4: Regenerate Drift code**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: completes; `git diff --stat lib/core/database/app_database.g.dart` shows the
generated `celebrationKind` accessors added.

- [ ] **Step 5: Write the test**

Append inside `main()` in `test/core/database_test.dart`:

```dart
  test('toys carry a nullable celebrationKind, null on the seeded toý', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final seeded =
        await (db.select(db.toys)..where((t) => t.id.equals('toy-default')))
            .getSingle();
    expect(seeded.celebrationKind, isNull);

    await (db.update(db.toys)..where((t) => t.id.equals('toy-default')))
        .write(const ToysCompanion(celebrationKind: Value('wedding')));
    final after =
        await (db.select(db.toys)..where((t) => t.id.equals('toy-default')))
            .getSingle();
    expect(after.celebrationKind, 'wedding');
  });
```

If `database_test.dart` does not already import them, ensure these imports are present
at the top of the file:

```dart
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
```

- [ ] **Step 6: Run the test**

Run: `flutter test test/core/database_test.dart`
Expected: PASS.

> Note: this verifies the column on a fresh v2 DB. A full v1→v2 upgrade test needs
> `drift_dev schema` snapshots, which this project doesn't yet have — out of scope here;
> the `onUpgrade` code is exercised manually by upgrading an existing install.

- [ ] **Step 7: Commit**

```bash
git add lib/core/database/app_database.dart lib/core/database/app_database.g.dart test/core/database_test.dart
git commit -m "feat(db): add nullable Toys.celebrationKind (schema v2 + migration)"
```

---

## Task 2: Celebration presets registry

**Files:**
- Create: `lib/features/setup/domain/celebration_presets.dart`
- Test: `test/features/setup/celebration_presets_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/features/setup/celebration_presets_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';

void main() {
  test('preset ids are unique', () {
    final ids = celebrationPresets.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('wedding has the 4-event sequence; every other preset has exactly 1', () {
    for (final p in celebrationPresets) {
      if (p.id == 'wedding') {
        expect(p.events.length, 4);
      } else {
        expect(p.events.length, 1, reason: '${p.id} should be single-event');
      }
    }
  });

  test('every preset has a non-empty budget-category set', () {
    for (final p in celebrationPresets) {
      expect(p.categories, isNotEmpty, reason: p.id);
    }
  });

  test('presetById finds a known preset and returns null otherwise', () {
    expect(presetById('sunnet')?.name, 'Sünnet toýy');
    expect(presetById('nope'), isNull);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/setup/celebration_presets_test.dart`
Expected: FAIL — `Target of URI doesn't exist: '...celebration_presets.dart'`.

- [ ] **Step 3: Write the registry**

Create `lib/features/setup/domain/celebration_presets.dart`:

```dart
/// The celebration types the app supports, used by the first-launch picker and
/// the seeder. Pure data — no DB. Display names are Turkmen literals for now
/// (l10n is a later pass).
enum CelebrationGroup { toylar, dini, beyleki }

class PresetEvent {
  final String name;
  final String? side; // 'joint' | 'bride' | 'groom' | null
  const PresetEvent(this.name, [this.side]);
}

class PresetCategory {
  final String name;
  const PresetCategory(this.name);
}

class CelebrationPreset {
  final String id;
  final String name;
  final CelebrationGroup group;
  final List<PresetEvent> events;
  final List<PresetCategory> categories;
  const CelebrationPreset({
    required this.id,
    required this.name,
    required this.group,
    required this.events,
    required this.categories,
  });
}

const _feastCategories = [
  PresetCategory('Toý mekany'),
  PresetCategory('Naharlar'),
  PresetCategory('Wideo / surat'),
  PresetCategory('Saz / bagşy'),
  PresetCategory('Çadyr'),
  PresetCategory('Ulag'),
  PresetCategory('Beýleki'),
];

const _weddingCategories = [
  PresetCategory('Toý mekany'),
  PresetCategory('Naharlar'),
  PresetCategory('Eşikler'),
  PresetCategory('Saz / bagşy'),
  PresetCategory('Ulag'),
  PresetCategory('Sowgatlar'),
  PresetCategory('Beýleki'),
];

CelebrationPreset _feast(
  String id,
  String name,
  CelebrationGroup group, [
  String? eventName,
]) =>
    CelebrationPreset(
      id: id,
      name: name,
      group: group,
      events: [PresetEvent(eventName ?? name)],
      categories: _feastCategories,
    );

final List<CelebrationPreset> celebrationPresets = [
  const CelebrationPreset(
    id: 'wedding',
    name: 'Toý',
    group: CelebrationGroup.toylar,
    events: [
      PresetEvent('Gudaçylyk', 'joint'),
      PresetEvent('Nika', 'joint'),
      PresetEvent('Gelin toýy', 'bride'),
      PresetEvent('Oglan öýi toýy', 'groom'),
    ],
    categories: _weddingCategories,
  ),
  _feast('sunnet', 'Sünnet toýy', CelebrationGroup.toylar),
  _feast('babek', 'Bäbek toýy', CelebrationGroup.toylar),
  _feast('gulluk', 'Gulluk toýy', CelebrationGroup.toylar),
  _feast('diplom', 'Diplom toýy', CelebrationGroup.toylar),
  _feast('jay', 'Jaý toýy', CelebrationGroup.toylar),
  _feast('sadaka', 'Sadaka', CelebrationGroup.dini),
  _feast('aydylan', 'Aýdylan', CelebrationGroup.dini),
  _feast('agyz-acar', 'Agyz açar', CelebrationGroup.dini),
  _feast('gurbanlyk', 'Gurbanlyk', CelebrationGroup.dini),
  _feast('doglan-gun', 'Doglan gün', CelebrationGroup.beyleki),
  _feast('bos', 'Boş', CelebrationGroup.beyleki, 'Dabara'),
];

CelebrationPreset? presetById(String id) {
  for (final p in celebrationPresets) {
    if (p.id == id) return p;
  }
  return null;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/setup/celebration_presets_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/setup/domain/celebration_presets.dart test/features/setup/celebration_presets_test.dart
git commit -m "feat(setup): celebration presets registry"
```

---

## Task 3: `SetupService.applyPreset`

**Files:**
- Create: `lib/features/setup/data/setup_service.dart`
- Test: `test/features/setup/setup_service_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/features/setup/setup_service_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/setup/data/setup_service.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';

void main() {
  late AppDatabase db;
  late SetupService setup;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    setup = SetupService(db);
  });
  tearDown(() async => db.close());

  Future<List<EventRow>> events() => (db.select(db.events)
        ..where((e) => e.toyId.equals('toy-default'))
        ..orderBy([(e) => OrderingTerm(expression: e.sortOrder)]))
      .get();

  test('wedding keeps the seeded 4-event template and stamps the kind', () async {
    await setup.applyPreset(
        toyId: 'toy-default', preset: presetById('wedding')!);

    final rows = await events();
    expect(rows.length, 4);
    final toy = await (db.select(db.toys)
          ..where((t) => t.id.equals('toy-default')))
        .getSingle();
    expect(toy.celebrationKind, 'wedding');
  });

  test('a feast preset replaces events + categories and stamps the kind',
      () async {
    await setup.applyPreset(
        toyId: 'toy-default', preset: presetById('sunnet')!);

    final rows = await events();
    expect(rows.length, 1);
    expect(rows.single.name, 'Sünnet toýy');

    final cats = await (db.select(db.budgetCategories)
          ..where((c) => c.toyId.equals('toy-default')))
        .get();
    expect(cats.length, 7);
    expect(cats.any((c) => c.name == 'Çadyr'), isTrue);
    expect(cats.any((c) => c.name == 'Sowgatlar'), isFalse);

    final toy = await (db.select(db.toys)
          ..where((t) => t.id.equals('toy-default')))
        .getSingle();
    expect(toy.celebrationKind, 'sunnet');
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/setup/setup_service_test.dart`
Expected: FAIL — `Target of URI doesn't exist: '...setup_service.dart'`.

- [ ] **Step 3: Write the service**

Create `lib/features/setup/data/setup_service.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';
import 'package:uuid/uuid.dart';

/// Configures an unconfigured toý from a chosen preset: stamps celebrationKind
/// and, for any non-wedding preset, replaces the pre-seeded wedding template
/// with the preset's events + budget categories.
class SetupService {
  final AppDatabase _db;
  SetupService(this._db);

  static const _uuid = Uuid();

  Future<void> applyPreset({
    required String toyId,
    required CelebrationPreset preset,
  }) async {
    await _db.transaction(() async {
      final now = DateTime.now();

      if (preset.id != 'wedding') {
        await (_db.delete(_db.events)..where((e) => e.toyId.equals(toyId))).go();
        await (_db.delete(_db.budgetCategories)
              ..where((c) => c.toyId.equals(toyId)))
            .go();

        for (var i = 0; i < preset.events.length; i++) {
          final pe = preset.events[i];
          await _db.into(_db.events).insert(EventsCompanion.insert(
                id: _uuid.v4(),
                toyId: toyId,
                name: pe.name,
                side: Value(pe.side),
                sortOrder: Value(i + 1),
                createdAt: now,
                updatedAt: now,
              ));
        }

        for (var i = 0; i < preset.categories.length; i++) {
          await _db.into(_db.budgetCategories).insert(
                BudgetCategoriesCompanion.insert(
                  id: _uuid.v4(),
                  toyId: toyId,
                  name: preset.categories[i].name,
                  sortOrder: Value(i + 1),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      }

      await (_db.update(_db.toys)..where((t) => t.id.equals(toyId))).write(
        ToysCompanion(
          celebrationKind: Value(preset.id),
          updatedAt: Value(now),
        ),
      );
    });
  }
}

final setupServiceProvider = Provider<SetupService>((ref) {
  return SetupService(ref.watch(appDatabaseProvider));
});
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/setup/setup_service_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/setup/data/setup_service.dart test/features/setup/setup_service_test.dart
git commit -m "feat(setup): SetupService.applyPreset configures the toý from a preset"
```

---

## Task 4: Picker screen + router redirect

**Files:**
- Create: `lib/features/setup/presentation/setup_screen.dart`
- Modify: `lib/core/routing/app_router.dart`
- Test: `test/core/routing/app_router_test.dart`

- [ ] **Step 1: Write the failing router tests**

In `test/core/routing/app_router_test.dart`, inside the `group('resolveRedirect', ...)`,
append these tests (existing tests call `resolveRedirect` without `celebrationConfigured`,
which will default to `true`, so they keep passing):

```dart
    test('Unconfigured toý redirects to setup after auth + onboarding', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        celebrationConfigured: false,
        location: '/app/home',
      );
      expect(result, equals('/setup'));
    });

    test('No redirect when already on the setup screen and unconfigured', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        celebrationConfigured: false,
        location: '/setup',
      );
      expect(result, isNull);
    });

    test('Configured toý on setup screen redirects home', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        celebrationConfigured: true,
        location: '/setup',
      );
      expect(result, equals('/app/home'));
    });

    test('PIN gate still precedes the setup gate', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: true,
        celebrationConfigured: false,
        location: '/app/home',
      );
      expect(result, equals('/pin'));
    });
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core/routing/app_router_test.dart`
Expected: FAIL — `No named parameter with the name 'celebrationConfigured'`.

- [ ] **Step 3: Extend `resolveRedirect`**

In `lib/core/routing/app_router.dart`, replace the entire `resolveRedirect` function with:

```dart
String? resolveRedirect({
  required bool isAuthenticated,
  required bool onboardingSeen,
  required String location,
  bool celebrationConfigured = true,
}) {
  final isOnLicense = location == '/license';
  final isOnPin = location == '/pin';
  final isOnSplash = location == '/';
  final isOnOnboarding = location == '/onboarding';
  final isOnSetup = location == '/setup';

  if (!onboardingSeen && !isOnOnboarding && !isOnSplash) {
    return '/onboarding';
  }

  if (onboardingSeen &&
      !isAuthenticated &&
      !isOnPin &&
      !isOnOnboarding &&
      !isOnSplash &&
      !isOnLicense) {
    return '/pin';
  }

  if (isAuthenticated && onboardingSeen && (isOnPin || isOnOnboarding)) {
    return '/app/home';
  }

  // Celebration setup gate: an authenticated, onboarded user whose active toý
  // has no celebrationKind must pick one before using the app.
  if (isAuthenticated &&
      onboardingSeen &&
      !celebrationConfigured &&
      !isOnSetup &&
      !isOnSplash &&
      !isOnLicense) {
    return '/setup';
  }

  if (isAuthenticated && onboardingSeen && celebrationConfigured && isOnSetup) {
    return '/app/home';
  }

  return null;
}
```

- [ ] **Step 4: Run router tests to verify they pass**

Run: `flutter test test/core/routing/app_router_test.dart`
Expected: PASS (new + all existing).

- [ ] **Step 5: Create the picker screen**

Create `lib/features/setup/presentation/setup_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/setup/data/setup_service.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

/// First-launch picker: choose the celebration to configure the active toý.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  static const _groupTitles = {
    CelebrationGroup.toylar: 'Toýlar',
    CelebrationGroup.dini: 'Dini dabaralar',
    CelebrationGroup.beyleki: 'Beýleki',
  };

  Future<void> _choose(
      BuildContext context, WidgetRef ref, CelebrationPreset preset) async {
    final toy = ref.read(activeToyProvider).valueOrNull;
    if (toy == null) return;
    await ref
        .read(setupServiceProvider)
        .applyPreset(toyId: toy.id, preset: preset);
    if (context.mounted) context.go('/app/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            const Text('Näme bellemekçi?', style: AppTextStyles.title),
            const SizedBox(height: 4),
            const Text(
              'Dabaranyň görnüşini saýlaň — soň üýtgedip bilersiňiz.',
              style: TextStyle(fontSize: 14, color: AppColors.text3),
            ),
            const SizedBox(height: 20),
            for (final group in CelebrationGroup.values) ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
                child: Text(
                  _groupTitles[group]!.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text3,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              for (final preset
                  in celebrationPresets.where((p) => p.group == group))
                _PresetRow(
                  preset: preset,
                  onTap: () => _choose(context, ref, preset),
                ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  final CelebrationPreset preset;
  final VoidCallback onTap;
  const _PresetRow({required this.preset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final subtitle = preset.events.length > 1
        ? '${preset.events.length} dabara'
        : 'Bir günlük dabara';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(preset.name, style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.text3)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 6: Wire the route + redirect into the router**

In `lib/core/routing/app_router.dart`:

(a) Add the import (with the other feature imports):

```dart
import 'package:toy_depderi/features/setup/presentation/setup_screen.dart';
```

(b) Add `activeToyProvider` to the imports if not already present:

```dart
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';
```

(c) In `_RouterRefreshNotifier`'s constructor, add a listener so the redirect
re-evaluates when the active toý loads/changes:

```dart
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<bool>(pinProvider, (_, __) => notifyListeners());
    ref.listen<bool>(onboardingSeenProvider, (_, __) => notifyListeners());
    ref.listen<Entitlement>(entitlementProvider, (_, __) => notifyListeners());
    ref.listen(activeToyProvider, (_, __) => notifyListeners());
  }
```

(d) In the `redirect:` callback of `appRouterProvider`, compute and pass
`celebrationConfigured`:

```dart
    redirect: (context, state) {
      final isAuthenticated = ref.read(pinProvider);
      final onboardingSeen = ref.read(onboardingSeenProvider);
      final toyAsync = ref.read(activeToyProvider);
      // While the toý is still loading, treat as configured so we don't bounce
      // to /setup prematurely; the refresh listener re-runs this once it loads.
      final celebrationConfigured =
          toyAsync.hasValue ? toyAsync.value?.celebrationKind != null : true;

      return resolveRedirect(
        isAuthenticated: isAuthenticated,
        onboardingSeen: onboardingSeen,
        celebrationConfigured: celebrationConfigured,
        location: state.matchedLocation,
      );
    },
```

(e) Add the `/setup` route as a top-level route (a sibling of `/onboarding` and
`/pin`, NOT inside the `ShellRoute` — the picker is full-screen with no bottom nav):

```dart
      GoRoute(path: '/setup', builder: (_, __) => const SetupScreen()),
```

- [ ] **Step 7: Verify analyze + full router test**

Run: `flutter analyze lib/features/setup lib/core/routing/app_router.dart`
Expected: `No issues found!`

Run: `flutter test test/core/routing/app_router_test.dart`
Expected: PASS.

Manual smoke check: wipe app data (or fresh install) → after onboarding/PIN you land on
the picker → choosing "Sünnet toýy" lands on the Toý tab showing a single "Sünnet toýy"
event; choosing "Toý" shows the 4 wedding events.

- [ ] **Step 8: Commit**

```bash
git add lib/features/setup/presentation/setup_screen.dart lib/core/routing/app_router.dart test/core/routing/app_router_test.dart
git commit -m "feat(setup): first-launch celebration picker + redirect gate"
```

---

## Task 5: Back up & restore `celebrationKind`

**Files:**
- Modify: `lib/core/services/backup_service.dart`
- Test: `test/core/services/backup_roundtrip_test.dart`

- [ ] **Step 1: Add the field to the round-trip test**

In `test/core/services/backup_roundtrip_test.dart`, the source DB is `sourceDb` and the
import target is `importedDb` (`ToysCompanion`/`Value` are already imported via
`app_database.dart` and `package:drift`).

(a) Stamp the seeded toý's celebrationKind on the source. Insert this inside the `try`
block, right after the `loanPayments` insert (the block ending at
`createdAt: now,\n          ));`) and before `final sourceService = ...`:

```dart
      await (sourceDb.update(sourceDb.toys)
            ..where((t) => t.id.equals('toy-default')))
          .write(const ToysCompanion(celebrationKind: Value('sunnet')));
```

(b) Assert it survives import. Add this right after the `payment` assertions (after
`expect(payment.amount, 250000);`):

```dart
      final restoredToy = (await (importedDb.select(importedDb.toys)
                ..where((t) => t.id.equals('toy-default')))
              .get())
          .single;
      expect(restoredToy.celebrationKind, 'sunnet');
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/services/backup_roundtrip_test.dart`
Expected: FAIL — the restored `celebrationKind` is `null` (not yet serialized).

- [ ] **Step 3: Serialize the field + bump the backup schema version**

In `lib/core/services/backup_service.dart`:

(a) Change `static const kBackupSchemaVersion = 1;` to:

```dart
  static const kBackupSchemaVersion = 2;
```

(b) In `_toyMap`, add the field (after `'is_active'`):

```dart
        'is_active': r.isActive,
        'celebration_kind': r.celebrationKind,
```

(c) In `_toyCompanion`, add (after the `isActive` line):

```dart
        isActive: Value((m['is_active'] as bool?) ?? true),
        celebrationKind: Value(m['celebration_kind'] as String?),
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/core/services/backup_roundtrip_test.dart`
Expected: PASS (including the existing tampered-checksum and too-new-version cases — the
too-new test uses `kBackupSchemaVersion + 1`, so it still holds).

- [ ] **Step 5: Commit**

```bash
git add lib/core/services/backup_service.dart test/core/services/backup_roundtrip_test.dart
git commit -m "feat(backup): round-trip celebrationKind (backup schema v2)"
```

---

## Task 6: Full verification

- [ ] **Step 1: Run the whole suite + analyzer**

Run: `flutter test && flutter analyze`
Expected: all tests pass; `No issues found!`

- [ ] **Step 2: Confirm clean tree**

Run: `git status --short`
Expected: empty.

---

## Done criteria

- `Toys.celebrationKind` exists (schema v2, migration in place, codegen committed).
- A pure-Dart presets registry (12 presets) drives the picker and seeder.
- `SetupService.applyPreset` keeps the wedding template or swaps in a feast preset's events + categories, stamping the kind.
- An unconfigured toý is redirected to `/setup`; choosing a preset lands on the configured Toý tab.
- `celebrationKind` survives backup export/import.
- `flutter test` + `flutter analyze` green; existing tests untouched (the seed is unchanged).

## Notes / follow-ups (not this plan)

- **l10n:** preset names + new screen strings are hardcoded Turkmen; the Codex l10n pass moves them to `app_tk.arb` + `app_ru.arb`.
- **Wedding side picker:** Stage 1's add-event sheet still has no `side` field. A small follow-up can show a bride/groom/joint picker when `celebrationKind == 'wedding'`.
- **Full v1→v2 migration test:** needs `drift_dev schema` snapshots; add when the project sets up Drift schema testing.

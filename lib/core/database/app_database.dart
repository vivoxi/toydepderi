import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

part 'app_database.g.dart';

// ─── TABLE DEFINITIONS ────────────────────────────────────────────────────────
//
// Toý depderi schema. Money is stored as integer minor units (×100). A per-row
// `currency` is 'TMT' or 'USD' with NO conversion (diaspora/gold tagging only).
// `Person` ≠ guest: a person persists across years; a guest record is one
// person's participation in one event (see GuestInvitations).

@DataClassName('HouseholdRow')
class Households extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A wedding instance. Groups events/budget/tasks so the future multi-toý
/// archive is a non-migration. v1 seeds one active toý.
@DataClassName('ToyRow')
class Toys extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text().references(Households, #id)();
  TextColumn get title => text()();
  TextColumn get brideName => text().nullable()();
  TextColumn get groomName => text().nullable()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  // The chosen celebration preset id (wedding, sunnet, …). Null = not yet
  // configured, which triggers the first-launch picker.
  TextColumn get celebrationKind => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A person in the household's social graph. Persists across years and events;
/// the subject of both guest lists and the gift ledger.
@DataClassName('PersonRow')
class People extends Table {
  TextColumn get id => text()();
  TextColumn get householdId => text().references(Households, #id)();
  TextColumn get fullName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get relation => text().nullable()(); // garyndaş | goňşy | dost …
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One stage of the toý sequence (UI: «Dabara»). Editable template — users
/// rename, reorder, delete, and add their own.
@DataClassName('EventRow')
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get toyId => text().references(Toys, #id)();
  TextColumn get name => text()();
  DateTimeColumn get scheduledDate => dateTime().nullable()();
  TextColumn get venue => text().nullable()();
  TextColumn get side => text().nullable()(); // bride | groom | joint
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One person's participation in one event — the guest×event matrix cell.
/// `partySize` (per event) drives the live per-event headcount.
@DataClassName('GuestInvitationRow')
class GuestInvitations extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text().references(Events, #id)();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get status =>
      text().withDefault(const Constant('invited'))(); // invited|confirmed|attended
  IntColumn get partySize => integer().withDefault(const Constant(1))();
  IntColumn get tableNumber => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A gift, in either direction. Received → our [eventId]; given → free-text
/// [occasion] (someone else's toý). Holds optional cash; non-cash components
/// are GiftItems. Reciprocity is shown, never computed.
@DataClassName('GiftRow')
class Gifts extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get direction => text()(); // received | given
  TextColumn get eventId => text().nullable().references(Events, #id)();
  TextColumn get occasion => text().nullable()();
  IntColumn get cashAmount => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('TMT'))();
  DateTimeColumn get giftDate => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A named non-cash component of a gift (haly, janly, altyn, lybas…), so one
/// gift can be cash + several items.
@DataClassName('GiftItemRow')
class GiftItems extends Table {
  TextColumn get id => text()();
  TextColumn get giftId => text().references(Gifts, #id)();
  TextColumn get itemType => text()(); // haly | janly | altyn | lybas | …
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A budget line (neutral preset or custom). `plannedAmount` here; actual spend
/// is the sum of Expenses in this category.
@DataClassName('BudgetCategoryRow')
class BudgetCategories extends Table {
  TextColumn get id => text()();
  TextColumn get toyId => text().references(Toys, #id)();
  TextColumn get name => text()();
  IntColumn get plannedAmount => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('TMT'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Actual spend against a budget category (optionally tied to one event).
@DataClassName('ExpenseRow')
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(BudgetCategories, #id)();
  TextColumn get eventId => text().nullable().references(Events, #id)();
  IntColumn get amount => integer()();
  TextColumn get currency => text().withDefault(const Constant('TMT'))();
  TextColumn get payee => text().nullable()();
  DateTimeColumn get spentDate => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Toý-financing borrowing (or lending). Running balance = amount − Σ payments.
/// Separate from gifts by design.
@DataClassName('LoanRow')
class Loans extends Table {
  TextColumn get id => text()();
  TextColumn get toyId => text().nullable().references(Toys, #id)();
  TextColumn get personId => text().references(People, #id)();
  TextColumn get direction =>
      text().withDefault(const Constant('borrowed'))(); // borrowed | lent
  IntColumn get amount => integer()();
  TextColumn get currency => text().withDefault(const Constant('TMT'))();
  DateTimeColumn get dateTaken => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A repayment against a [Loans] row.
@DataClassName('LoanPaymentRow')
class LoanPayments extends Table {
  TextColumn get id => text()();
  TextColumn get loanId => text().references(Loans, #id)();
  IntColumn get amount => integer()();
  DateTimeColumn get paidDate => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A planning task, optionally keyed to one event.
@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get toyId => text().references(Toys, #id)();
  TextColumn get eventId => text().nullable().references(Events, #id)();
  TextColumn get title => text()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get assignee => text().nullable()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── KEPT FROM THE FORK (settings + licensing) ────────────────────────────────

@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get displayCurrency => text().withDefault(const Constant('TMT'))();
  TextColumn get defaultCurrency => text().withDefault(const Constant('TMT'))();
  RealColumn get defaultRate => real().withDefault(const Constant(20.0))();
  BoolColumn get pinEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get pinHash => text().nullable()();
  BoolColumn get autoApplyCreditBalance =>
      boolean().withDefault(const Constant(false))();
  TextColumn get language => text().withDefault(const Constant('tk'))();
  BoolColumn get cloudEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get expensesEnabled =>
      boolean().withDefault(const Constant(true))();

  TextColumn get userName => text().nullable()();

  // Kassa (cash book). Enabled by default; opening balance in TMT cents.
  BoolColumn get kassaEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get openingCashTmt => integer().withDefault(const Constant(0))();

  // Last successful backup (loud last-backup home state). Folds the former
  // backup_metadata table into settings.
  DateTimeColumn get lastBackupAt => dateTime().nullable()();
  TextColumn get lastBackupLocation => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LicenseStateRow')
class LicenseState extends Table {
  IntColumn get id => integer()();
  BoolColumn get manualEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get voiceEnabled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get lastVerifiedAt => dateTime().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get tokenHash => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ─── DATABASE ─────────────────────────────────────────────────────────────────

@DriftDatabase(tables: [
  Households,
  Toys,
  People,
  Events,
  GuestInvitations,
  Gifts,
  GiftItems,
  BudgetCategories,
  Expenses,
  Loans,
  LoanPayments,
  Tasks,
  AppSettings,
  LicenseState,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaults();
          await customStatement(
              'CREATE INDEX idx_people_household ON people(household_id)');
          await customStatement(
              'CREATE INDEX idx_events_toy ON events(toy_id, sort_order)');
          await customStatement(
              'CREATE INDEX idx_invitations_event ON guest_invitations(event_id)');
          await customStatement(
              'CREATE INDEX idx_invitations_person ON guest_invitations(person_id)');
          await customStatement(
              'CREATE INDEX idx_gifts_person ON gifts(person_id, direction)');
          await customStatement(
              'CREATE INDEX idx_gift_items_gift ON gift_items(gift_id)');
          await customStatement(
              'CREATE INDEX idx_expenses_category ON expenses(category_id)');
          await customStatement(
              'CREATE INDEX idx_loan_payments_loan ON loan_payments(loan_id)');
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(toys, toys.celebrationKind);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Seeds the single household, an active toý, the default (editable) event
  /// template, and neutral budget categories so the app is usable on first run.
  Future<void> _seedDefaults() async {
    final now = DateTime.now();

    await into(households).insert(HouseholdsCompanion(
      id: const Value('hh-default'),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));

    await into(toys).insert(ToysCompanion(
      id: const Value('toy-default'),
      householdId: const Value('hh-default'),
      title: const Value('Biziň toýumyz'),
      isActive: const Value(true),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));

    const events = [
      ('evt-gudacylyk', 'Gudaçylyk', 'joint', 1),
      ('evt-nika', 'Nika', 'joint', 2),
      ('evt-gelin-toyy', 'Gelin toýy', 'bride', 3),
      ('evt-oglan-oyi', 'Oglan öýi toýy', 'groom', 4),
    ];
    for (final (id, name, side, order) in events) {
      await into(this.events).insert(EventsCompanion(
        id: Value(id),
        toyId: const Value('toy-default'),
        name: Value(name),
        side: Value(side),
        sortOrder: Value(order),
        createdAt: Value(now),
        updatedAt: Value(now),
      ));
    }

    const categories = [
      ('cat-toy-mekany', 'Toý mekany', 1),
      ('cat-naharlar', 'Naharlar', 2),
      ('cat-esikler', 'Eşikler', 3),
      ('cat-saz', 'Saz / bagşy', 4),
      ('cat-ulag', 'Ulag', 5),
      ('cat-sowgatlar', 'Sowgatlar', 6),
      ('cat-beyleki', 'Beýleki', 7),
    ];
    for (final (id, name, order) in categories) {
      await into(budgetCategories).insert(BudgetCategoriesCompanion(
        id: Value(id),
        toyId: const Value('toy-default'),
        name: Value(name),
        sortOrder: Value(order),
        createdAt: Value(now),
        updatedAt: Value(now),
      ));
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'toy_depderi.db'));
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    return NativeDatabase.createInBackground(file);
  });
}

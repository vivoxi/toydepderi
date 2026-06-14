import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/guests/data/guest_dao.dart';
import 'package:toy_depderi/features/toy/presentation/toy_providers.dart';

final guestDaoProvider = Provider<GuestDao>((ref) {
  return GuestDao(ref.watch(appDatabaseProvider));
});

/// People in the active toý's household.
final peopleProvider = StreamProvider<List<PersonRow>>((ref) {
  final toy = ref.watch(activeToyProvider).valueOrNull;
  if (toy == null) return Stream.value(const []);
  return ref.watch(guestDaoProvider).watchPeople(toy.householdId);
});

/// Set of `eventId|personId` keys for fast matrix-cell lookup.
final invitedKeysProvider = StreamProvider<Set<String>>((ref) {
  final events = ref.watch(toyEventsProvider).valueOrNull ?? const [];
  final eventIds = events.map((e) => e.event.id).toList();
  return ref
      .watch(guestDaoProvider)
      .watchInvitations(eventIds)
      .map((rows) => {for (final r in rows) '${r.eventId}|${r.personId}'});
});

/// Party size per invitation, keyed `eventId|personId` — drives the count
/// shown in each matrix cell.
final invitationPartySizesProvider = StreamProvider<Map<String, int>>((ref) {
  final events = ref.watch(toyEventsProvider).valueOrNull ?? const [];
  final eventIds = events.map((e) => e.event.id).toList();
  return ref.watch(guestDaoProvider).watchInvitations(eventIds).map(
        (rows) => {
          for (final r in rows) '${r.eventId}|${r.personId}': r.partySize,
        },
      );
});

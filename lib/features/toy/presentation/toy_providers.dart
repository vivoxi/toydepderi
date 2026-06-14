import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/toy/data/toy_dao.dart';

final toyDaoProvider = Provider<ToyDao>((ref) {
  return ToyDao(ref.watch(appDatabaseProvider));
});

/// The active toý (the one being planned). Null only before the seed runs.
final activeToyProvider = StreamProvider<ToyRow?>((ref) {
  return ref.watch(toyDaoProvider).watchActiveToy();
});

/// The active toý's event sequence with per-event headcount.
final toyEventsProvider =
    StreamProvider<List<EventWithHeadcount>>((ref) {
  final toy = ref.watch(activeToyProvider).valueOrNull;
  if (toy == null) return Stream.value(const []);
  return ref.watch(toyDaoProvider).watchEvents(toy.id);
});

/// Total guests across the toý (max single-event headcount — the number a
/// venue ultimately asks for is the biggest event, not the sum across events,
/// which would double-count people invited to several).
final toyTotalGuestsProvider = Provider<int>((ref) {
  final events = ref.watch(toyEventsProvider).valueOrNull ?? const [];
  if (events.isEmpty) return 0;
  return events.map((e) => e.headcount).reduce((a, b) => a > b ? a : b);
});

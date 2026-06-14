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
      occasion: !isReceived && state.occasion.trim().isNotEmpty
          ? state.occasion.trim()
          : null,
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

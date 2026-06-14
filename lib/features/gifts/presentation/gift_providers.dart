import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';

final giftDaoProvider = Provider<GiftDao>((ref) {
  return GiftDao(ref.watch(appDatabaseProvider));
});

/// 'received' (Alnan) or 'given' (Berlen) — the ledger direction toggle.
final giftDirectionProvider = StateProvider<String>((ref) => 'received');

final recentGiftsProvider = StreamProvider<List<GiftWithDetails>>((ref) {
  final direction = ref.watch(giftDirectionProvider);
  return ref.watch(giftDaoProvider).watchRecentGifts(direction);
});

/// Full giving history for one person, both directions — the reciprocity view.
final personGiftsProvider =
    StreamProvider.family<List<GiftWithDetails>, String>((ref, personId) {
  return ref.watch(giftDaoProvider).watchPersonGifts(personId);
});

/// Distinct item types entered before — the "recently used" chip tier. Re-read
/// when the gift ledger changes so freshly-typed custom types appear.
final recentItemTypesProvider = FutureProvider<List<String>>((ref) {
  ref.watch(recentGiftsProvider); // invalidate when the ledger changes
  return ref.watch(giftDaoProvider).recentItemTypes();
});

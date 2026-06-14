import 'package:toy_depderi/features/auth/data/pin_repository.dart'
    show AbstractSecureStorage;

/// Decides — once, on the first run of the monetized build — whether this
/// install is "grandfathered" (ROADMAP §5.2 / §13 #7).
///
/// Heuristic: if no license/trial exists yet AND the device already holds
/// ledger data (a pre-monetization install), it is grandfathered — exempt from
/// Free caps and granted the currently-shipping Pro features. Fresh/empty
/// installs are not grandfathered (they get the 30-day trial, then Free).
///
/// The decision is computed once and frozen: a grandfathered user who later
/// deletes data stays grandfathered; the flag is never recomputed.
class FirstLaunchService {
  static const grandfatheredKey = 'grandfathered';

  final AbstractSecureStorage _storage;

  const FirstLaunchService(this._storage);

  /// Returns whether this install is grandfathered, persisting the decision on
  /// first call. [existingRecordCount] supplies the current count of
  /// pre-monetization ledger records (contacts + entries + payments); it is
  /// only invoked when no decision has been stored yet.
  Future<bool> resolveGrandfathered({
    required Future<int> Function() existingRecordCount,
  }) async {
    final cached = await _storage.read(key: grandfatheredKey);
    if (cached != null) {
      return cached == 'true';
    }
    final hasData = await existingRecordCount() > 0;
    await _storage.write(key: grandfatheredKey, value: hasData.toString());
    return hasData;
  }
}

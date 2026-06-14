import 'package:freezed_annotation/freezed_annotation.dart';

part 'plan.freezed.dart';

/// The user's monetization plan state — the single source of truth that every
/// Free cap and Pro feature gate keys off.
enum Plan { free, pro, proTrial }

/// Features that require Pro (paid license, active trial, or a grandfathered
/// install). They unlock together — there is a single Pro tier.
///
/// [reminders] has no shipping feature yet; the gate attaches when reminders
/// are built (ROADMAP §5.2).
enum ProFeature {
  reminders,
  iouSharing,
  excelExport,
  cloudBackup,
  voice,
  smartAdd,
  autoInsert,
  // The Notes capture inbox (voice / Smart Add / text / photo drafts). Gating
  // it Pro puts the whole AI capture surface behind one line.
  notes,
}

/// Resolved entitlement for the current device. Built by the entitlement engine
/// from the license, trial, and grandfathered inputs; consumed by feature gates
/// and cap checks.
@freezed
class Entitlement with _$Entitlement {
  const factory Entitlement({
    required Plan plan,
    DateTime? expiresAt,
    @Default(false) bool grandfathered,
  }) = _Entitlement;

  const Entitlement._();

  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  /// Pro-equivalent access: a live paid/trial plan, or a grandfathered install.
  bool get isPro =>
      ((plan == Plan.pro || plan == Plan.proTrial) && !isExpired) ||
      grandfathered;

  /// Free caps apply only to a genuinely-free, non-grandfathered user.
  bool get capsApply => !isPro;

  /// All Pro features unlock together (single tier) — including [ProFeature.voice].
  ///
  /// Voice is intentionally NOT gated on the license token's `voice_enabled`
  /// claim. The invariant that keeps the local gate and the server-side voice
  /// gate ([voice-parse] checks `voice_enabled`) in agreement is that **every
  /// token the app can obtain carries `voice_enabled: true`**:
  ///   • activate-license signs `voice_enabled: isPro ? true : …` and the only
  ///     plan sold is `pro`;
  ///   • issue-trial signs `voice_enabled: true`.
  /// Grandfathered installs have no token at all, so honoring the claim
  /// literally would wrongly strip their voice — hence the gate keys off [isPro].
  bool can(ProFeature feature) => isPro;
}

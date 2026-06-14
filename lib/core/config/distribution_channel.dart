/// Build-flavor / distribution channel (ROADMAP §4). Selected at compile time
/// via `--dart-define=DIST_CHANNEL=...`. Drives payment-CTA gating: the Play TM
/// build must never show a purchase CTA or external payment (§4.2).
enum DistributionChannel { directTm, playTmConsumption, globalIap }

/// Parses the channel name from the build define. Unknown/empty → [directTm]
/// (the safe default for the manual-payment Direct APK build).
DistributionChannel distributionChannelFromName(String? name) {
  switch (name) {
    case 'playTmConsumption':
      return DistributionChannel.playTmConsumption;
    case 'globalIap':
      return DistributionChannel.globalIap;
    case 'directTm':
    default:
      return DistributionChannel.directTm;
  }
}

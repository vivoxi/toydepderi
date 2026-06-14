import 'package:toy_depderi/core/config/distribution_channel.dart';

/// Runtime configuration for the app.
///
/// Toý is offline / no-server: the Supabase URL/anon-key fields and the `.env`
/// loader from the hasap fork were removed. Only the build flavor / distribution
/// channel remains, supplied via `--dart-define=DIST_CHANNEL=...`.
class RuntimeConfig {
  static const _distChannelEnv = String.fromEnvironment('DIST_CHANNEL');

  /// Build flavor / distribution channel. Defaults to
  /// [DistributionChannel.directTm].
  final DistributionChannel distributionChannel;

  const RuntimeConfig({
    this.distributionChannel = DistributionChannel.directTm,
  });

  static Future<RuntimeConfig> load() async {
    return RuntimeConfig(
      distributionChannel: distributionChannelFromName(
        _distChannelEnv.isNotEmpty ? _distChannelEnv : null,
      ),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/localization/tk_material_localizations.dart';
import 'package:toy_depderi/core/routing/app_router.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/theme/app_theme.dart';

// Turkmen (tk) is not in flutter_localizations. The Material delegate lives in
// tk_material_localizations.dart (wraps Russian, overrides user-visible strings
// with Turkmen). Cupertino still serves Russian strings as a crash-safe fallback
// — Cupertino widgets are not used in the visible UI.
class _TkCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TkCupertinoLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tk';
  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('ru'));
  @override
  bool shouldReload(_TkCupertinoLocalizationsDelegate old) => false;
}

class ToyDepderiApp extends ConsumerWidget {
  const ToyDepderiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.read(appRouterProvider);

    return MaterialApp.router(
      title: 'Toý depderi',
      theme: appTheme(),
      routerConfig: router,
      // Honour the user's system font-size preference, but cap it so very large
      // scales (which traders' devices are often set to) can't shatter the
      // fixed-height tiles/pills. 1.3x is comfortably larger while staying safe.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child!,
      ),
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // Turkmen fallback delegates (tk not in flutter_localizations)
        TkMaterialLocalizationsDelegate(),
        _TkCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/features/guide/presentation/guide_screen.dart';

Widget _host(Locale locale) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const GuideScreen(),
  );
}

void main() {
  testWidgets('guide renders the current add and notes sections',
      (tester) async {
    final l = lookupAppLocalizations(const Locale('ru'));
    await tester.pumpWidget(_host(const Locale('ru')));
    await tester.pumpAndSettle();

    expect(find.text(l.guideSec1Title), findsOneWidget);
    expect(find.text(l.guideSec2Title), findsOneWidget);
    expect(find.text(l.guideSec3Title), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(l.guideSec5Title),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text(l.guideSec4Title), findsOneWidget);
    expect(find.text(l.guideSec5Title), findsOneWidget);
  });

  test('Turkmen and Russian guide copy describe the current flow', () {
    final tk = lookupAppLocalizations(const Locale('tk'));
    final ru = lookupAppLocalizations(const Locale('ru'));

    expect(tk.guideSec1Body, contains('Kontakt bar'));
    expect(tk.guideSec3Body, contains('çykdajy'));
    expect(tk.guideSec4Body, contains('bir-bir ýapmak gerek däl'));
    expect(tk.guideSec5Body, contains('tekst bilen bellik'));

    expect(ru.guideSec1Body, contains('С контактом'));
    expect(ru.guideSec3Body, contains('расход'));
    expect(
      ru.guideSec4Body,
      contains('закрывать каждый долг отдельно не нужно'),
    );
    expect(ru.guideSec5Body, contains('текстовую заметку'));
  });
}

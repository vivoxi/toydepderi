import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/localization/tk_material_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const delegate = TkMaterialLocalizationsDelegate();

  test('supports only the Turkmen locale', () {
    expect(delegate.isSupported(const Locale('tk')), isTrue);
    expect(delegate.isSupported(const Locale('ru')), isFalse);
    expect(delegate.isSupported(const Locale('en')), isFalse);
  });

  test('overrides user-visible strings with Turkmen (no Russian leakage)',
      () async {
    final tk = await delegate.load(const Locale('tk'));

    // The exact symptom from the UX review: the scrim was announced as the
    // Russian "Маска". It must now be Turkmen.
    expect(tk.scrimLabel, 'Örtük');
    expect(tk.scrimLabel, isNot('Маска'));

    expect(tk.modalBarrierDismissLabel, 'Ýap');
    expect(tk.okButtonLabel, 'Bolýar');
    expect(tk.cancelButtonLabel, 'Ýatyr');
    expect(tk.saveButtonLabel, 'Sakla');
    // Text-selection toolbar.
    expect(tk.copyButtonLabel, 'Göçür');
    expect(tk.cutButtonLabel, 'Kes');
    expect(tk.pasteButtonLabel, 'Goý');
    expect(tk.selectAllButtonLabel, 'Hemmesini saýla');
  });

  test('forwards non-overridden members to the Russian base', () async {
    final tk = await delegate.load(const Locale('tk'));
    final ru =
        await GlobalMaterialLocalizations.delegate.load(const Locale('ru'));

    // Date/number machinery still behaves like Russian (Turkmenistan-aligned),
    // proving the forwarding layer is wired up.
    final date = DateTime(2024, 3, 9);
    expect(tk.formatMonthYear(date), ru.formatMonthYear(date));
    expect(tk.formatFullDate(date), ru.formatFullDate(date));
    expect(tk.firstDayOfWeekIndex, ru.firstDayOfWeekIndex);
    expect(tk.narrowWeekdays, ru.narrowWeekdays);
  });
}

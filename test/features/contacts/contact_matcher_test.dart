import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_matcher.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';

Contact _c(String name) => Contact(
      id: name,
      name: name,
      type: ContactType.customer,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

void main() {
  group('resolveContactByName', () {
    final contacts = [_c('Aman Myradow'), _c('Maral'), _c('Al')];

    test('forward substring match returns the unique contact', () {
      expect(resolveContactByName('aman', contacts)?.name, 'Aman Myradow');
    });

    test('match is case-insensitive', () {
      expect(resolveContactByName('MARAL', contacts)?.name, 'Maral');
    });

    test('reverse match: parsed name contains the contact name (≥3 chars)', () {
      expect(resolveContactByName('Maral Atayewa', contacts)?.name, 'Maral');
    });

    test('short contact names (<3 chars) are not reverse-matched', () {
      // "Al" is 2 chars; "Aly geldi" contains "al" but the <3 guard skips the
      // reverse direction, so "Al" must not match.
      expect(resolveContactByName('Aly geldi', contacts), isNull);
    });

    test('no match returns null', () {
      expect(resolveContactByName('Berdi', contacts), isNull);
    });

    test('ambiguous (multiple matches) returns null', () {
      final two = [_c('Aman'), _c('Amanmyrat')];
      expect(resolveContactByName('aman', two), isNull);
    });

    test('null / empty / whitespace parsed name returns null', () {
      expect(resolveContactByName(null, contacts), isNull);
      expect(resolveContactByName('', contacts), isNull);
      expect(resolveContactByName('   ', contacts), isNull);
    });
  });
}

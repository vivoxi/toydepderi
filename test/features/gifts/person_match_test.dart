import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/gifts/presentation/person_match.dart';

PersonRow _person(String id, String name) => PersonRow(
      id: id,
      householdId: 'hh-default',
      fullName: name,
      relation: null,
      phone: null,
      note: null,
      isDeleted: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  final people = [
    _person('p1', 'Döwlet aga'),
    _person('p2', 'Maýa daýza'),
  ];

  test('exactMatch ignores case and surrounding whitespace', () {
    expect(exactMatch('  döwlet aga ', people)?.id, 'p1');
  });

  test('exactMatch returns null when nothing equals', () {
    expect(exactMatch('Serdar', people), isNull);
  });

  test('exactMatch returns null for empty input', () {
    expect(exactMatch('   ', people), isNull);
  });

  test('likelyDuplicate flags a substring near-match', () {
    expect(likelyDuplicate('döwlet', people)?.id, 'p1');
  });

  test('likelyDuplicate returns null when an exact match exists', () {
    expect(likelyDuplicate('Döwlet aga', people), isNull);
  });

  test('likelyDuplicate returns null for too-short or unrelated input', () {
    expect(likelyDuplicate('a', people), isNull);
    expect(likelyDuplicate('Bibijan', people), isNull);
  });
}

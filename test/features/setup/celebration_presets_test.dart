import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/setup/domain/celebration_presets.dart';

void main() {
  test('preset ids are unique', () {
    final ids = celebrationPresets.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('wedding has the 4-event sequence; every other preset has exactly 1', () {
    for (final p in celebrationPresets) {
      if (p.id == 'wedding') {
        expect(p.events.length, 4);
      } else {
        expect(p.events.length, 1, reason: '${p.id} should be single-event');
      }
    }
  });

  test('every preset has a non-empty budget-category set', () {
    for (final p in celebrationPresets) {
      expect(p.categories, isNotEmpty, reason: p.id);
    }
  });

  test('presetById finds a known preset and returns null otherwise', () {
    expect(presetById('sunnet')?.name, 'Sünnet toýy');
    expect(presetById('nope'), isNull);
  });
}

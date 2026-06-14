import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/entitlements/first_launch_service.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart'
    show AbstractSecureStorage;

class _FakeStorage implements AbstractSecureStorage {
  final Map<String, String?> _data = {};

  @override
  Future<String?> read({required String key}) async => _data[key];

  @override
  Future<void> write({required String key, required String? value}) async =>
      _data[key] = value;

  @override
  Future<void> delete({required String key}) async => _data.remove(key);
}

void main() {
  group('FirstLaunchService.resolveGrandfathered', () {
    test('data present on first launch → grandfathered + persisted', () async {
      final storage = _FakeStorage();
      final svc = FirstLaunchService(storage);

      final result = await svc.resolveGrandfathered(existingRecordCount: () async => 7);

      expect(result, isTrue);
      expect(await storage.read(key: FirstLaunchService.grandfatheredKey), 'true');
    });

    test('empty install on first launch → not grandfathered + persisted', () async {
      final storage = _FakeStorage();
      final svc = FirstLaunchService(storage);

      final result = await svc.resolveGrandfathered(existingRecordCount: () async => 0);

      expect(result, isFalse);
      expect(await storage.read(key: FirstLaunchService.grandfatheredKey), 'false');
    });

    test('decision is frozen: later calls read cache, ignore new counts', () async {
      final storage = _FakeStorage();
      final svc = FirstLaunchService(storage);

      // First launch with data → grandfathered.
      await svc.resolveGrandfathered(existingRecordCount: () async => 3);

      // User deletes all data; counter would now be 0 — but the decision holds,
      // and the count callback must NOT be invoked again.
      var called = false;
      final result = await svc.resolveGrandfathered(existingRecordCount: () async {
        called = true;
        return 0;
      });

      expect(result, isTrue);
      expect(called, isFalse);
    });
  });
}

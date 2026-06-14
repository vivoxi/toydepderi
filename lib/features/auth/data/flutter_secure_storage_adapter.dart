import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'pin_repository.dart';

/// Wraps [FlutterSecureStorage] behind [AbstractSecureStorage] for production use.
class FlutterSecureStorageAdapter implements AbstractSecureStorage {
  final FlutterSecureStorage _storage;

  const FlutterSecureStorageAdapter(this._storage);

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String? value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

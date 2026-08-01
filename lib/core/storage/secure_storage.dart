// lib/core/storage/secure_storage.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../constants/storage_keys.dart';

/// Thin wrapper around [FlutterSecureStorage] for the credentials we need to
/// keep encrypted at rest (auth token, role, user id).
///
/// Registered as a lazy singleton so the interceptor, repositories and blocs
/// all share the same instance via `get_it`.
@lazySingleton
class SecureStorage {
  const SecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<void> writeToken(String token) =>
      _storage.write(key: StorageKeys.authToken, value: token);

  Future<String?> readToken() => _storage.read(key: StorageKeys.authToken);

  Future<void> writeRole(String role) =>
      _storage.write(key: StorageKeys.userRole, value: role);

  Future<String?> readRole() => _storage.read(key: StorageKeys.userRole);

  Future<void> writeUserId(String id) =>
      _storage.write(key: StorageKeys.userId, value: id);

  Future<String?> readUserId() => _storage.read(key: StorageKeys.userId);

  Future<void> deleteToken() => _storage.delete(key: StorageKeys.authToken);

  Future<void> clear() => _storage.deleteAll();
}

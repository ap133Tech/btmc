// lib/features/auth/data/datasources/auth_local_data_source.dart

import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/secure_storage.dart';
import '../models/user_model.dart';

/// Persists / reads the session credentials from secure storage.
abstract class AuthLocalDataSource {
  Future<void> cacheSession({required UserModel user, required String token});

  Future<void> clearSession();

  Future<bool> hasToken();

  /// The cached role name ("Driver" / "Conductor"), or null if not logged in.
  Future<String?> getRole();
}

@Injectable(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final SecureStorage _storage;

  @override
  Future<void> cacheSession({
    required UserModel user,
    required String token,
  }) async {
    try {
      await _storage.writeToken(token);
      await _storage.writeRole(user.role);
      await _storage.writeUserId(user.id.toString());
    } catch (e) {
      throw CacheException('Failed to persist session: $e');
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await _storage.clear();
    } catch (e) {
      throw CacheException('Failed to clear session: $e');
    }
  }

  @override
  Future<bool> hasToken() async {
    try {
      final token = await _storage.readToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      throw CacheException('Failed to read session: $e');
    }
  }

  @override
  Future<String?> getRole() async {
    try {
      return await _storage.readRole();
    } catch (e) {
      throw CacheException('Failed to read role: $e');
    }
  }
}

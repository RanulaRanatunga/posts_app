import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/token_store.dart';
import '../models/auth_session_model.dart';

abstract interface class AuthLocalDataSource implements TokenStore {
  Future<void> cacheSession(AuthSessionModel session);

  Future<AuthSessionModel?> readSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._storage);

  static const String sessionKey = 'auth_session';

  final FlutterSecureStorage _storage;

  @override
  Future<void> cacheSession(AuthSessionModel session) async {
    try {
      await _storage.write(
        key: sessionKey,
        value: jsonEncode(session.toCacheJson()),
      );
    } catch (_) {
      throw const CacheException('Could not persist the session');
    }
  }

  @override
  Future<AuthSessionModel?> readSession() async {
    final String? raw;
    try {
      raw = await _storage.read(key: sessionKey);
    } catch (_) {
      throw const CacheException('Could not read the stored session');
    }
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) throw const ParsingException('Cached session is malformed');
      return AuthSessionModel.fromCacheJson(Map<String, dynamic>.from(decoded));
    } on AppException {
      await clear();
      return null;
    } catch (_) {
      await clear();
      return null;
    }
  }

  @override
  Future<String?> readAccessToken() async {
    final session = await readSession();
    return session?.accessToken;
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: sessionKey);
    } catch (_) {
      throw const CacheException('Could not clear the stored session');
    }
  }
}

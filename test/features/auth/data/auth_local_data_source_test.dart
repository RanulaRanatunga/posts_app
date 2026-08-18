import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:posts_app/features/auth/data/models/auth_session_model.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStorage storage;
  late AuthLocalDataSourceImpl dataSource;

  final session = AuthSessionModel.fromLoginResponse(Fixtures.loginResponse());

  setUpAll(registerCommonFallbacks);

  setUp(() {
    storage = MockSecureStorage();
    dataSource = AuthLocalDataSourceImpl(storage);
  });

  group('cacheSession', () {
    test('cacheSession_withValidSession_writesEncodedJsonToSecureStorage', () async {
      when(() => storage.write(key: any(named: 'key'), value: any(named: 'value')))
          .thenAnswer((_) async {});

      await dataSource.cacheSession(session);

      final captured = verify(
        () => storage.write(
          key: AuthLocalDataSourceImpl.sessionKey,
          value: captureAny(named: 'value'),
        ),
      ).captured.single as String;

      final decoded = jsonDecode(captured) as Map<String, dynamic>;
      expect(decoded['accessToken'], 'access-token-123');
      expect((decoded['user'] as Map<String, dynamic>)['username'], 'emilys');
    });

    test('cacheSession_whenStorageThrows_throwsCacheException', () async {
      when(() => storage.write(key: any(named: 'key'), value: any(named: 'value')))
          .thenThrow(Exception('keychain unavailable'));

      expect(
        () => dataSource.cacheSession(session),
        throwsA(isA<CacheException>()),
      );
    });
  });

  group('readSession', () {
    test('readSession_withNothingStored_returnsNull', () async {
      when(() => storage.read(key: any(named: 'key'))).thenAnswer((_) async => null);

      expect(await dataSource.readSession(), isNull);
    });

    test('readSession_withStoredSession_returnsDeserializedSession', () async {
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => jsonEncode(session.toCacheJson()));

      final restored = await dataSource.readSession();

      expect(restored, isNotNull);
      expect(restored!.accessToken, 'access-token-123');
      expect(restored.user.username, 'emilys');
    });

    test('readSession_withCorruptPayload_clearsStorageAndReturnsNull', () async {
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => 'not-json-at-all');
      when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

      expect(await dataSource.readSession(), isNull);
      verify(() => storage.delete(key: AuthLocalDataSourceImpl.sessionKey)).called(1);
    });

    test('readSession_whenStorageThrows_throwsCacheException', () async {
      when(() => storage.read(key: any(named: 'key')))
          .thenThrow(Exception('keychain unavailable'));

      expect(() => dataSource.readSession(), throwsA(isA<CacheException>()));
    });
  });

  group('readAccessToken', () {
    test('readAccessToken_withStoredSession_returnsTheToken', () async {
      when(() => storage.read(key: any(named: 'key')))
          .thenAnswer((_) async => jsonEncode(session.toCacheJson()));

      expect(await dataSource.readAccessToken(), 'access-token-123');
    });

    test('readAccessToken_withNoSession_returnsNull', () async {
      when(() => storage.read(key: any(named: 'key'))).thenAnswer((_) async => null);

      expect(await dataSource.readAccessToken(), isNull);
    });
  });

  group('clear', () {
    test('clear_deletesTheSessionKey', () async {
      when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

      await dataSource.clear();

      verify(() => storage.delete(key: AuthLocalDataSourceImpl.sessionKey)).called(1);
    });

    test('clear_whenStorageThrows_throwsCacheException', () async {
      when(() => storage.delete(key: any(named: 'key')))
          .thenThrow(Exception('keychain unavailable'));

      expect(() => dataSource.clear(), throwsA(isA<CacheException>()));
    });
  });
}

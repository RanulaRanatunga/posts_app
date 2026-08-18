import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/error/result.dart';
import 'package:posts_app/features/auth/data/models/auth_session_model.dart';
import 'package:posts_app/features/auth/data/repositories/auth_repository_impl.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRemoteDataSource remote;
  late MockAuthLocalDataSource local;
  late AuthRepositoryImpl repository;

  final session = AuthSessionModel.fromLoginResponse(Fixtures.loginResponse());

  setUpAll(registerCommonFallbacks);

  setUp(() {
    remote = MockAuthRemoteDataSource();
    local = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(remote: remote, local: local);
  });

  void stubLoginThrows(Object exception) {
    when(() => remote.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),).thenThrow(exception);
  }

  group('login', () {
    test('login_withValidCredentials_returnsSessionAndPersistsToken', () async {
      when(() => remote.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),).thenAnswer((_) async => session);
      when(() => local.cacheSession(any())).thenAnswer((_) async {});

      final result = await repository.login(
        username: 'emilys',
        password: 'emilyspass',
      );

      expect(result, isA<Success<dynamic>>());
      expect(result.valueOrNull?.accessToken, 'access-token-123');

      // Persistence is the part that makes login survive a restart, so assert
      // it explicitly rather than trusting the happy-path return value.
      verify(() => local.cacheSession(session)).called(1);
    });

    test('login_forwardsTheExactCredentialsToTheRemoteSource', () async {
      when(() => remote.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),).thenAnswer((_) async => session);
      when(() => local.cacheSession(any())).thenAnswer((_) async {});

      await repository.login(username: 'michaelw', password: 'michaelwpass');

      verify(
        () => remote.login(username: 'michaelw', password: 'michaelwpass'),
      ).called(1);
    });

    test('login_onHttp400_returnsInvalidCredentialsFailure', () async {
      // DummyJSON answers bad credentials with 400, not 401.
      stubLoginThrows(const ApiException('Invalid credentials', statusCode: 400));

      final result = await repository.login(username: 'nope', password: 'nope');

      expect(result.failureOrNull, isA<InvalidCredentialsFailure>());
      verifyNever(() => local.cacheSession(any()));
    });

    test('login_onHttp401_returnsInvalidCredentialsFailure', () async {
      stubLoginThrows(const ApiException('Unauthorized', statusCode: 401));

      final result = await repository.login(username: 'nope', password: 'nope');

      expect(result.failureOrNull, isA<InvalidCredentialsFailure>());
    });

    test('login_onHttp500_returnsServerFailureCarryingTheStatusCode', () async {
      stubLoginThrows(const ApiException('Boom', statusCode: 503));

      final result = await repository.login(username: 'emilys', password: 'x');

      final failure = result.failureOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 503);
    });

    test('login_onNetworkException_returnsNetworkFailure', () async {
      stubLoginThrows(const NetworkException());

      final result = await repository.login(username: 'emilys', password: 'x');

      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('login_onTimeout_returnsTimeoutFailure', () async {
      stubLoginThrows(const RequestTimeoutException());

      final result = await repository.login(username: 'emilys', password: 'x');

      expect(result.failureOrNull, isA<TimeoutFailure>());
    });

    test('login_onMalformedResponse_returnsParsingFailure', () async {
      stubLoginThrows(const ParsingException());

      final result = await repository.login(username: 'emilys', password: 'x');

      expect(result.failureOrNull, isA<ParsingFailure>());
    });

    test('login_whenPersistenceFails_returnsCacheFailure', () async {
      when(() => remote.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          ),).thenAnswer((_) async => session);
      when(() => local.cacheSession(any())).thenThrow(const CacheException());

      final result = await repository.login(
        username: 'emilys',
        password: 'emilyspass',
      );

      expect(result.failureOrNull, isA<CacheFailure>());
    });

    test('login_onUnexpectedError_returnsUnknownFailure', () async {
      stubLoginThrows(StateError('something entirely unexpected'));

      final result = await repository.login(username: 'emilys', password: 'x');

      expect(result.failureOrNull, isA<UnknownFailure>());
    });
  });

  group('restoreSession', () {
    test('restoreSession_withStoredSession_returnsIt', () async {
      when(() => local.readSession()).thenAnswer((_) async => session);

      final result = await repository.restoreSession();

      expect(result.valueOrNull?.accessToken, 'access-token-123');
    });

    test('restoreSession_withNothingStored_returnsSuccessWithNull', () async {
      // Never having logged in is a normal state, not an error.
      when(() => local.readSession()).thenAnswer((_) async => null);

      final result = await repository.restoreSession();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isNull);
    });

    test('restoreSession_whenStorageThrows_returnsCacheFailure', () async {
      when(() => local.readSession()).thenThrow(const CacheException());

      final result = await repository.restoreSession();

      expect(result.failureOrNull, isA<CacheFailure>());
    });
  });

  group('logout', () {
    test('logout_clearsThePersistedSession', () async {
      when(() => local.clear()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result.isSuccess, isTrue);
      verify(() => local.clear()).called(1);
    });

    test('logout_whenClearFails_returnsCacheFailure', () async {
      when(() => local.clear()).thenThrow(const CacheException());

      final result = await repository.logout();

      expect(result.failureOrNull, isA<CacheFailure>());
    });
  });
}

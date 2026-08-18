import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/error/result.dart';
import 'package:posts_app/features/auth/data/models/auth_session_model.dart';
import 'package:posts_app/features/auth/domain/entities/auth_session.dart';
import 'package:posts_app/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;

  final session = AuthSessionModel.fromLoginResponse(Fixtures.loginResponse());

  setUpAll(registerCommonFallbacks);

  setUp(() => repository = MockAuthRepository());

  AuthBloc buildBloc() => AuthBloc(repository: repository);

  group('initial state', () {
    test('initialState_isUnknown_soTheSplashScreenHoldsUntilRestoreFinishes',
        () {
      expect(buildBloc().state.status, AuthStatus.unknown);
    });
  });

  group('AuthSessionRestoreRequested', () {
    blocTest<AuthBloc, AuthState>(
      'restoreSession_withPersistedSession_emitsAuthenticated',
      setUp: () => when(() => repository.restoreSession())
          .thenAnswer((_) async => Success<AuthSession?>(session)),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated)
            .having((s) => s.user?.username, 'username', 'emilys'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'restoreSession_withNoPersistedSession_emitsUnauthenticated',
      setUp: () => when(() => repository.restoreSession())
          .thenAnswer((_) async => const Success<AuthSession?>(null)),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.unauthenticated),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'restoreSession_onCacheFailure_emitsUnauthenticatedRatherThanStalling',
      setUp: () => when(() => repository.restoreSession()).thenAnswer(
          (_) async => const ResultFailure<AuthSession?>(CacheFailure())),
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthSessionRestoreRequested()),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.unauthenticated),
      ],
    );
  });

  group('AuthLoginSubmitted', () {
    blocTest<AuthBloc, AuthState>(
      'login_withValidCredentials_emitsSubmittingThenAuthenticated',
      setUp: () => when(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => Success<AuthSession>(session)),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthLoginSubmitted(username: 'emilys', password: 'emilyspass'),
      ),
      expect: () => <Matcher>[
        isA<AuthState>().having(
            (s) => s.loginStatus, 'loginStatus', LoginStatus.submitting),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated)
            .having((s) => s.loginStatus, 'loginStatus', LoginStatus.idle)
            .having((s) => s.session, 'session', session),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'login_withInvalidCredentials_emitsFailureAndStaysUnauthenticated',
      setUp: () => when(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async =>
            const ResultFailure<AuthSession>(InvalidCredentialsFailure()),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthLoginSubmitted(username: 'emilys', password: 'wrong'),
      ),
      expect: () => <Matcher>[
        isA<AuthState>().having(
            (s) => s.loginStatus, 'loginStatus', LoginStatus.submitting),
        isA<AuthState>()
            .having((s) => s.loginStatus, 'loginStatus', LoginStatus.failure)
            .having(
                (s) => s.failure, 'failure', isA<InvalidCredentialsFailure>())
            .having((s) => s.status, 'status', AuthStatus.unknown),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'login_onNetworkFailure_emitsNetworkFailureState',
      setUp: () => when(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
          (_) async => const ResultFailure<AuthSession>(NetworkFailure())),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthLoginSubmitted(username: 'emilys', password: 'emilyspass'),
      ),
      expect: () => <Matcher>[
        isA<AuthState>().having(
            (s) => s.loginStatus, 'loginStatus', LoginStatus.submitting),
        isA<AuthState>()
            .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'login_withEmptyFields_failsFastWithoutCallingTheRepository',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const AuthLoginSubmitted(username: '  ', password: '')),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.loginStatus, 'loginStatus', LoginStatus.failure),
      ],
      verify: (_) => verifyNever(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ),
    );

    blocTest<AuthBloc, AuthState>(
      'login_trimsWhitespaceFromTheUsername',
      setUp: () => when(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => Success<AuthSession>(session)),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthLoginSubmitted(
            username: '  emilys  ', password: 'emilyspass'),
      ),
      verify: (_) => verify(
        () => repository.login(username: 'emilys', password: 'emilyspass'),
      ).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'login_whenSubmittedTwiceRapidly_onlyIssuesOneRequest',
      setUp: () => when(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {
        // Simulate a slow network so the second tap lands mid-flight.
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return Success<AuthSession>(session);
      }),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const AuthLoginSubmitted(
            username: 'emilys', password: 'emilyspass'))
        ..add(const AuthLoginSubmitted(
            username: 'emilys', password: 'emilyspass')),
      wait: const Duration(milliseconds: 150),
      verify: (_) => verify(
        () => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).called(1),
    );
  });

  group('AuthLogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'logout_clearsTheSessionAndEmitsUnauthenticated',
      setUp: () => when(() => repository.logout())
          .thenAnswer((_) async => const Success<void>(null)),
      build: buildBloc,
      seed: () => AuthState(status: AuthStatus.authenticated, session: session),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.unauthenticated)
            .having((s) => s.session, 'session', isNull),
      ],
      verify: (_) => verify(() => repository.logout()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'logout_whenClearingStorageFails_stillSignsTheUserOutLocally',
      setUp: () => when(() => repository.logout())
          .thenAnswer((_) async => const ResultFailure<void>(CacheFailure())),
      build: buildBloc,
      seed: () => AuthState(status: AuthStatus.authenticated, session: session),
      act: (bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.unauthenticated)
            .having((s) => s.session, 'session', isNull),
      ],
    );
  });
  

  group('AuthErrorDismissed', () {
    blocTest<AuthBloc, AuthState>(
      'errorDismissed_clearsTheInlineFailure',
      build: buildBloc,
      seed: () => const AuthState(
        status: AuthStatus.unauthenticated,
        loginStatus: LoginStatus.failure,
        failure: InvalidCredentialsFailure(),
      ),
      act: (bloc) => bloc.add(const AuthErrorDismissed()),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((s) => s.failure, 'failure', isNull)
            .having((s) => s.loginStatus, 'loginStatus', LoginStatus.idle),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'errorDismissed_withNothingToClear_emitsNothing',
      build: buildBloc,
      seed: () => const AuthState(status: AuthStatus.unauthenticated),
      act: (bloc) => bloc.add(const AuthErrorDismissed()),
      expect: () => <Matcher>[],
    );
  });
}

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository repository})
      : _repository = repository,
        super(const AuthState()) {
    on<AuthSessionRestoreRequested>(_onRestoreRequested);
    on<AuthLoginSubmitted>(_onLoginSubmitted, transformer: droppable());
    on<AuthLogoutRequested>(_onLogoutRequested, transformer: droppable());
    on<AuthErrorDismissed>(_onErrorDismissed);
  }

  final AuthRepository _repository;

  Future<void> _onRestoreRequested(
    AuthSessionRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _repository.restoreSession();
    result.fold(
      onSuccess: (session) => emit(
        session == null
            ? const AuthState(status: AuthStatus.unauthenticated)
            : AuthState(status: AuthStatus.authenticated, session: session),
      ),
      onFailure: (_) => emit(const AuthState(status: AuthStatus.unauthenticated)),
    );
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final username = event.username.trim();
    final password = event.password;

    if (username.isEmpty || password.isEmpty) {
      emit(state.copyWith(
        loginStatus: LoginStatus.failure,
        failure: const InvalidCredentialsFailure('Please enter both a username and a password.'),
      ),);
      return;
    }

    emit(state.copyWith(loginStatus: LoginStatus.submitting, clearFailure: true));

    final result = await _repository.login(username: username, password: password);

    result.fold(
      onSuccess: (session) => emit(
        AuthState(
          status: AuthStatus.authenticated,
          loginStatus: LoginStatus.idle,
          session: session,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(loginStatus: LoginStatus.failure, failure: failure),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void _onErrorDismissed(AuthErrorDismissed event, Emitter<AuthState> emit) {
    if (state.failure == null && state.loginStatus == LoginStatus.idle) return;
    emit(state.copyWith(loginStatus: LoginStatus.idle, clearFailure: true));
  }
}

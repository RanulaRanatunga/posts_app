part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

enum LoginStatus { idle, submitting, failure }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.loginStatus = LoginStatus.idle,
    this.session,
    this.failure,
  });

  final AuthStatus status;
  final LoginStatus loginStatus;
  final AuthSession? session;
  final Failure? failure;

  User? get user => session?.user;
  bool get isSubmitting => loginStatus == LoginStatus.submitting;

  AuthState copyWith({
    AuthStatus? status,
    LoginStatus? loginStatus,
    AuthSession? session,
    Failure? failure,
    bool clearSession = false,
    bool clearFailure = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      loginStatus: loginStatus ?? this.loginStatus,
      session: clearSession ? null : (session ?? this.session),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, loginStatus, session, failure];
}

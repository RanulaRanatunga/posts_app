import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Result<AuthSession>> login({
    required String username,
    required String password,
  }) async {
    try {
      final session = await _remote.login(username: username, password: password);
      await _local.cacheSession(session);
      return Success<AuthSession>(session);
    } on AppException catch (exception) {
      return ResultFailure<AuthSession>(_mapLoginException(exception));
    } catch (_) {
      return const ResultFailure<AuthSession>(UnknownFailure());
    }
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    try {
      final session = await _local.readSession();
      return Success<AuthSession?>(session);
    } on AppException {
      return const ResultFailure<AuthSession?>(CacheFailure());
    } catch (_) {
      return const ResultFailure<AuthSession?>(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _local.clear();
      return const Success<void>(null);
    } on AppException {
      return const ResultFailure<void>(CacheFailure('Could not sign you out cleanly.'));
    } catch (_) {
      return const ResultFailure<void>(UnknownFailure());
    }
  }

  Failure _mapLoginException(AppException exception) {
    return switch (exception) {
      NetworkException() => const NetworkFailure(),
      RequestTimeoutException() => const TimeoutFailure(),
      ParsingException() => const ParsingFailure(),
      CacheException() => const CacheFailure('Signed in, but the session could not be saved.'),
      ApiException(:final statusCode) => switch (statusCode) {
          400 || 401 || 403 => const InvalidCredentialsFailure(),
          final int code when code >= 500 => ServerFailure(
              'The server is having trouble. Please try again shortly.',
              code,
            ),
          _ => ServerFailure(exception.message, statusCode),
        },
    };
  }
}

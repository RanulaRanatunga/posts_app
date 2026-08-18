import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection.',
  ]);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'The request took too long. Please try again.',
  ]);
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([
    super.message = 'Invalid username or password.',
  ]);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Your session has expired. Please sign in again.',
  ]);
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Something went wrong on our side. Please try again.',
    this.statusCode,
  ]);
  final int? statusCode;

  @override
  List<Object?> get props => <Object?>[message, statusCode];
}

class ParsingFailure extends Failure {
  const ParsingFailure(
      [super.message = 'We could not read the server response.',]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read locally stored data.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}

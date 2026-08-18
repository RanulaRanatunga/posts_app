sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network unavailable']);
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException([super.message = 'Request timed out']);
}

class ApiException extends AppException {
  const ApiException(super.message, {this.statusCode});
  final int? statusCode;
}

class ParsingException extends AppException {
  const ParsingException([super.message = 'Malformed server response']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Local storage failure']);
}

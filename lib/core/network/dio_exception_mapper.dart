import 'package:dio/dio.dart';

import '../error/exceptions.dart';

AppException mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const RequestTimeoutException();

    case DioExceptionType.connectionError:
      return const NetworkException();

    case DioExceptionType.cancel:
      return const NetworkException('Request was cancelled');

    case DioExceptionType.badCertificate:
      return const NetworkException('Could not establish a secure connection');

    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      return ApiException(
        _messageFromResponse(error.response) ?? 'Request failed ($statusCode)',
        statusCode: statusCode,
      );

    case DioExceptionType.unknown:
      final inner = error.error;
      if (inner != null && inner.toString().contains('SocketException')) {
        return const NetworkException();
      }
      return const NetworkException('Could not reach the server');

    default:
      return const NetworkException('Could not reach the server');
  }
}

String? _messageFromResponse(Response<dynamic>? response) {
  final data = response?.data;
  if (data is Map && data['message'] is String) {
    final message = data['message'] as String;
    if (message.trim().isNotEmpty) return message;
  }
  return null;
}

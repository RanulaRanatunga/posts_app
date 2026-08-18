import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/network/dio_exception_mapper.dart';

void main() {
  final requestOptions = RequestOptions(path: '/posts');

  DioException dioException(
    DioExceptionType type, {
    Response<dynamic>? response,
    Object? error,
  }) {
    return DioException(
      requestOptions: requestOptions,
      type: type,
      response: response,
      error: error,
    );
  }

  group('mapDioException', () {
    test('mapDioException_onConnectionTimeout_returnsRequestTimeoutException', () {
      final result = mapDioException(dioException(DioExceptionType.connectionTimeout));
      expect(result, isA<RequestTimeoutException>());
    });

    test('mapDioException_onReceiveTimeout_returnsRequestTimeoutException', () {
      final result = mapDioException(dioException(DioExceptionType.receiveTimeout));
      expect(result, isA<RequestTimeoutException>());
    });

    test('mapDioException_onConnectionError_returnsNetworkException', () {
      final result = mapDioException(dioException(DioExceptionType.connectionError));
      expect(result, isA<NetworkException>());
    });

    test('mapDioException_onSocketExceptionWrappedAsUnknown_returnsNetworkException', () {
      final result = mapDioException(
        dioException(DioExceptionType.unknown, error: 'SocketException: failed host lookup'),
      );
      expect(result, isA<NetworkException>());
    });

    test('mapDioException_onBadResponse_preservesStatusCode', () {
      final result = mapDioException(
        dioException(
          DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 500,
            data: <String, dynamic>{'message': 'Internal error'},
          ),
        ),
      );

      expect(result, isA<ApiException>());
      expect((result as ApiException).statusCode, 500);
      expect(result.message, 'Internal error');
    });

    test('mapDioException_onBadResponseWithoutMessage_buildsFallbackMessage', () {
      final result = mapDioException(
        dioException(
          DioExceptionType.badResponse,
          response: Response<dynamic>(requestOptions: requestOptions, statusCode: 404),
        ),
      );

      expect(result, isA<ApiException>());
      expect((result as ApiException).statusCode, 404);
      expect(result.message, contains('404'));
    });

    test('mapDioException_onBadCertificate_returnsNetworkException', () {
      final result = mapDioException(dioException(DioExceptionType.badCertificate));
      expect(result, isA<NetworkException>());
    });
  });
}

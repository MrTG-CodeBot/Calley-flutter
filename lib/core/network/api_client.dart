import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import 'api_exception.dart';

/// Shared Dio client with base configuration and readable error mapping.
class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
  }) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        'Connection timed out. Please check your internet and try again.',
        isNetworkError: true,
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ApiException(
        'No internet connection or server unreachable.',
        isNetworkError: true,
      );
    }

    final statusCode = error.response?.statusCode;
    final body = error.response?.data;

    if (body is Map<String, dynamic>) {
      final serverMessage = body['message'] ?? body['error'];
      if (serverMessage is String && serverMessage.trim().isNotEmpty) {
        return ApiException(serverMessage.trim(), statusCode: statusCode);
      }
    }

    if (statusCode == 404) {
      return const ApiException(
        'Service endpoint not found (404).',
        statusCode: 404,
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return ApiException(
        'Server error ($statusCode). Please try again later.',
        statusCode: statusCode,
      );
    }

    return ApiException(
      error.message ?? 'Something went wrong. Please try again.',
      statusCode: statusCode,
    );
  }
}

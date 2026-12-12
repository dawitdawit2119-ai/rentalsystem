import 'package:dio/dio.dart';
import '../error/failures.dart';
import '../security/secure_storage.dart';
import 'api_endpoints.dart';

class ApiClient {
  late final Dio dio;
  final SecureStorage secureStorage;

  ApiClient({
    required this.secureStorage,
    Dio? customDio,
    String? baseUrl,
  }) {
    dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiEndpoints.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await secureStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            // Token expired or invalid
            await secureStorage.clearAll();
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Map DioException into domain Failure
  Failure handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return const NetworkFailure(
              'Connection timed out. Please check your network connection.');
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final responseData = error.response?.data;
          String message = 'An unexpected server error occurred';

          if (responseData is Map<String, dynamic>) {
            if (responseData['message'] != null) {
              if (responseData['message'] is List) {
                message = (responseData['message'] as List).join(', ');
              } else {
                message = responseData['message'].toString();
              }
            } else if (responseData['error'] != null) {
              message = responseData['error'].toString();
            }
          }

          if (statusCode == 401) {
            return AuthFailure(message, statusCode: statusCode);
          }
          return ServerFailure(message, statusCode: statusCode);
        case DioExceptionType.cancel:
          return const ServerFailure('Request was cancelled.');
        default:
          return ServerFailure(error.message ?? 'Unknown network error');
      }
    }
    return ServerFailure(error.toString());
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw handleError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw handleError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw handleError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw handleError(e);
    }
  }
}

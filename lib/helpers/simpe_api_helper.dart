import 'package:dio/dio.dart';
import 'package:news_bay/library.dart';

class ApiHelper {
  ApiHelper._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
  }

  static final ApiHelper instance = ApiHelper._internal();

  late final Dio _dio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _wrap(
      () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _wrap(
      () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
  }) {
    return _wrap(() => _dio.put<T>(path, data: data, options: options));
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Options? options,
  }) {
    return _wrap(() => _dio.delete<T>(path, data: data, options: options));
  }

  void setAuthToken(String? token) {
    if (token == null) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<Response<T>> _wrap<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final ApiErrorType type;

  ApiException(this.message, {this.statusCode, required this.type});

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          'The connection timed out. Please try again.',
          type: ApiErrorType.timeout,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'No internet connection. Please check your network.',
          type: ApiErrorType.network,
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final serverMessage = _extractServerMessage(e.response?.data);
        if (status == 400 || status == 401) {
          return ApiException(
            serverMessage ?? 'Invalid username or password.',
            statusCode: status,
            type: ApiErrorType.unauthorized,
          );
        }
        return ApiException(
          serverMessage ?? 'Something went wrong (code $status).',
          statusCode: status,
          type: ApiErrorType.server,
        );
      case DioExceptionType.cancel:
        return ApiException('Request cancelled.', type: ApiErrorType.unknown);
      default:
        return ApiException(
          'Unexpected error. Please try again.',
          type: ApiErrorType.unknown,
        );
    }
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }

  @override
  String toString() => message;
}

enum ApiErrorType { network, timeout, unauthorized, server, unknown }

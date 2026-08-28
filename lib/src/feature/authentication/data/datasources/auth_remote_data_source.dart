import 'package:dio/dio.dart';
import 'package:news_bay/src/core/data/models/login_response_model.dart';
import 'package:news_bay/src/core/data/models/user_model.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/network/api_client.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  });

  Future<UserModel> getCurrentUser(String accessToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/login',
        data: {'username': username, 'password': password, 'expiresInMins': 30},
      );
      return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<UserModel> getCurrentUser(String accessToken) async {
    try {
      final response = await apiClient.dio.get(
        '/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Exception _mapDioException(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return NetworkException();
    }
    final statusCode = e.response?.statusCode;

    if (statusCode == 400 || statusCode == 401) {
      final message =
          _extractMessage(e.response?.data) ?? 'Invalid username or password.';
      return UnauthorizedException(message);
    }
    if (statusCode != null) {
      final message =
          _extractMessage(e.response?.data) ?? 'Server error ($statusCode).';
      return ServerException(message, statusCode: statusCode);
    }
    return ServerException(e.message ?? 'Unknown network error.');
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String?;
    }
    return null;
  }
}

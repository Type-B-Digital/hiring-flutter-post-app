import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../exeptions/exceptions_and_errors.dart';
import '../../../models/user_model.dart';

abstract class AuthAPIFunctions {
  Future<User> login({required String username, required String password});
  Future<User> getCurrentUser(String token);
}

class AuthAPIFunctionsData implements AuthAPIFunctions {
  final http.Client client;
  final String baseUrl;

  AuthAPIFunctionsData({required this.client, required this.baseUrl});

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/auth/login');
    try {
      final response = await client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'expiresInMins': 60,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        throw AuthException(
          data['message'] as String? ?? 'Invalid credentials',
        );
      } else {
        throw ServerException(
          message: 'Server error occurred during login',
          statusCode: response.statusCode,
        );
      }
    } on AuthException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  @override
  Future<User> getCurrentUser(String token) async {
    final url = Uri.parse('$baseUrl/auth/me');
    try {
      final response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data, tokenOverride: token);
      } else if (response.statusCode == 401) {
        throw const AuthException('Session expired. Please log in again.');
      } else {
        throw ServerException(
          message: 'Failed to fetch user profile',
          statusCode: response.statusCode,
        );
      }
    } on AuthException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }
}

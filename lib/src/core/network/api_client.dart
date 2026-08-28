import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:news_bay/src/core/config/app_config.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/core/services/global_key_services.dart';
import 'package:news_bay/src/core/storage/secure_storage_service.dart';

class ApiClient {
  final Dio dio;
  final SecureStorageService storageService;
  final GlobalKeyServices globalKeyServices;

  ApiClient({
    required this.storageService,
    required this.globalKeyServices,
    Dio? dio,
  }) : dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: AppConfig.apiBaseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 15),
               headers: {'Content-Type': 'application/json'},
             ),
           ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storageService.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isLoginCall = error.requestOptions.path.contains('/auth/login');
          if (error.response?.statusCode == 401 && !isLoginCall) {
            await storageService.clearSession();
            globalKeyServices.navigatorKey.currentState
                ?.pushNamedAndRemoveUntil(
                  RouteConstants.loginScreen,
                  (route) => false,
                );
            globalKeyServices.messengerKey.currentState
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text(
                    'Your session has expired. Please log in again.',
                  ),
                  backgroundColor: AppColors.critical,
                ),
              );
          }
          handler.next(error);
        },
      ),
    );
  }
}

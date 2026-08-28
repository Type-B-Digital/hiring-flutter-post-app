import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

class AppConfig {
  AppConfig._();

  //^ App defaults
  static const String appName = String.fromEnvironment('APP_NAME');
  static const String appId = String.fromEnvironment('APP_ID');

  static const String baseUrl = String.fromEnvironment('API_BASE_URL');
  static const int paginationLimit = int.fromEnvironment('PAGINATION_LIMIT');
  static const Duration debounceMs = Duration(
    milliseconds: int.fromEnvironment('SEARCH_DEBOUNCE_MS'),
  );

  static const String appFont = 'LexendDeca';
  static const IconData errorIcon = Icons.error_rounded;
  static const Locale defaultLocale = Locale('en', 'US');
  static const bool routeLogs = false;

  //^ Animation defaults
  static const Duration defaultDuration = Duration(milliseconds: 300);
  static const Duration durationHalf = Duration(milliseconds: 150);
  static const Duration durationDouble = Duration(milliseconds: 600);
  static const Cubic defaultCurve = Curves.easeInOut;
  static ScrollBehavior defaultScrollBehavior = const MaterialScrollBehavior().copyWith(
    physics: const BouncingScrollPhysics(),
  );
}

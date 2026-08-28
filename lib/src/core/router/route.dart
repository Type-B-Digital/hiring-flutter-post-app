import 'package:flutter/material.dart';
import 'package:news_bay/src/core/presentation/screens/main_screen.dart';
import 'package:news_bay/src/core/presentation/screens/splash_screen.dart';
import 'package:news_bay/src/core/presentation/screens/unknown.screen.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/feature/authentication/presentation/screen/login_screen.dart';
import 'package:news_bay/src/feature/home/presentation/screen/post_detail_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteConstants.splashScreen:
        return MaterialPageRoute(
          settings: RouteSettings(name: RouteConstants.splashScreen),
          builder: (context) {
            return SplashScreen();
          },
        );
      case RouteConstants.loginScreen:
        return MaterialPageRoute(
          settings: RouteSettings(name: RouteConstants.loginScreen),
          builder: (context) {
            return LoginScreen();
          },
        );
      case RouteConstants.mainScreen:
        return MaterialPageRoute(
          settings: RouteSettings(name: RouteConstants.mainScreen),
          builder: (context) {
            return MainScreen();
          },
        );
      case RouteConstants.postDetailScreen:
        return MaterialPageRoute(
          settings: RouteSettings(name: RouteConstants.postDetailScreen),
          builder: (context) {
            final form = settings.arguments as PostDetailScreen;
            return PostDetailScreen(postId: form.postId);
          },
        );
    }
    return MaterialPageRoute(builder: (_) => UnknownScreen());
  }
}

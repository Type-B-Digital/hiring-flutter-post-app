import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/splash/splash_screen.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const SplashScreen(),
      scrollBehavior: AppConfig.defaultScrollBehavior,
      // navigatorKey: navigatorKey,
      // scaffoldMessengerKey: messengerKey,
      // initialRoute: AppRoute.splashScreen.name,
      // navigatorObservers: [LoaderNavigatorObserver()],
      title: AppConfig.appName,
      locale: AppConfig.defaultLocale,
      theme: AppTheme.lightTheme,
      color: AppColors.white,
    );
  }
}

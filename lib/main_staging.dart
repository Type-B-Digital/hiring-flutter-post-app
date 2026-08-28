import 'package:flutter/material.dart';
import 'package:news_bay/app.dart';
import 'package:news_bay/src/core/di/injector.dart';
import 'package:news_bay/src/core/presentation/screens/system_error_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  ErrorWidget.builder = (errorDetails) => CustomSystemErrorScreen();
  runApp(const NewsBayApp());
}

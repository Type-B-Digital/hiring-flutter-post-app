import 'package:flutter/material.dart';
import 'core/config/app_config.dart';
import 'main.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const config = AppConfig(
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 10,
    environment: Environment.dev,
    searchBounceMS: 300,
  );
  runApp(const MyApp(config: config));
}

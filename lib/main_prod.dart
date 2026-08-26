import 'package:flutter/material.dart';
import 'core/config/app_config.dart';
import 'main.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const config = AppConfig(
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 20,
    searchBounceMS: 800,
    environment: Environment.prod,
  );
  runApp(const MyApp(config: config));
}

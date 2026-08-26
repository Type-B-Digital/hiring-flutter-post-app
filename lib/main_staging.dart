import 'package:flutter/material.dart';
import 'core/config/app_config.dart';
import 'main.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const config = AppConfig(
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 15,
    searchBounceMS: 500,
    environment: Environment.staging,
  );
  runApp(const MyApp(config: config));
}

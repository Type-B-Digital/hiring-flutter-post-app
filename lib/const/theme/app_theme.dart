import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';

class AppTheme {
  AppTheme._();

  static const List<BoxShadow> customDarkShadow = [
    // BoxShadow(color: AppColors.blackOp20, blurRadius: 8, offset: Offset(0, 0), spreadRadius: 4),
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: AppConfig.appFont,
      textSelectionTheme: const TextSelectionThemeData(
        // selectionHandleColor: AppColors.whiteSd20,
        // selectionColor: AppColors.whiteOp30,
        // cursorColor: AppColors.whiteOp50,
      ),

      brightness: Brightness.light,
    );
  }
}

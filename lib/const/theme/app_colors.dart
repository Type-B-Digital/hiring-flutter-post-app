// dart format width=200
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color primary1 = Color(0xFF41AC85);
  static const Color primary2 = Color(0xFF093726);
  static const Color secondary = Color(0xFF6C6C78);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color onSurface = Color(0xFF131317);
  static const Color success = Color(0xFFA4D325);
  static const Color critical = Color(0xFFEB5A5A);
  static const Color warning = Color(0xFFFABE3C);
  static const Color line = Color(0xFFE5E5E5);

  static const Color transparentBlack = Color(0x00000000);

  static const Gradient loginGradient = LinearGradient(colors: [primary1, Color(0xFF127970)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
}

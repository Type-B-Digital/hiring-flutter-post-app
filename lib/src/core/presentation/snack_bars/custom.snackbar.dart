import 'package:flutter/material.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';

ScaffoldFeatureController customSnackBar(
  BuildContext context,
  String msg, {
  double height = 30,
  Color backgroundColor = AppColors.critical,
  Duration duration = const Duration(milliseconds: 4000),
  SnackBarAction? actionButton,
}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  final snackBar = SnackBar(
    backgroundColor: backgroundColor,
    content: Text(msg, style: TextStyle(color: AppColors.white)),
    duration: (actionButton != null) ? Duration(minutes: 1) : duration,
    action: actionButton,
  );
  return ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

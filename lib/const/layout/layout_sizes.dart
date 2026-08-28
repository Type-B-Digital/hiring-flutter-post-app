import 'package:flutter/material.dart';

class Layout {
  Layout._();

  static double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
  static double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;
  static double screenWidthFactor(BuildContext context, double factor) =>
      MediaQuery.of(context).size.width * factor;
  static double screenHeightFactor(BuildContext context, double factor) =>
      MediaQuery.of(context).size.height * factor;
  static double screenTopPadding(BuildContext context) => MediaQuery.of(context).padding.top;
  static double screenBottomPadding(BuildContext context) => MediaQuery.of(context).padding.bottom;
  static double keyboardHeight(BuildContext context) =>
      MediaQuery.of(context).viewInsets.bottom +
      MediaQuery.of(Scaffold.of(context).context).viewInsets.bottom;
  static EdgeInsets padding(EdgeInsetsGeometry padding) => padding.resolve(TextDirection.ltr);
}

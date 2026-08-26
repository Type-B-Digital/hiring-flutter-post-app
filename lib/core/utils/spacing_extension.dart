import 'package:flutter/material.dart';

extension SpacingExtension on double {
  Widget get vSpace => SizedBox(height: this);
  Widget get hSpace => SizedBox(width: this);
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newsbay/core/utils/spacing_extension.dart';

void main() {
  group('SpacingExtension', () {
    test('vSpace_returnsSizedBoxWithCorrectHeight', () {
      const height = 16.0;
      final widget = height.vSpace;

      expect(widget, isA<SizedBox>());
      final sizedBox = widget as SizedBox;
      expect(sizedBox.height, equals(16.0));
      expect(sizedBox.width, isNull);
    });

    test('hSpace_returnsSizedBoxWithCorrectWidth', () {
      const width = 24.0;
      final widget = width.hSpace;

      expect(widget, isA<SizedBox>());
      final sizedBox = widget as SizedBox;
      expect(sizedBox.width, equals(24.0));
      expect(sizedBox.height, isNull);
    });
  });
}

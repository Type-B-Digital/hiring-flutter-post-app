import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';

class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    this.style = AppTextStyle.text16Bk,
    super.key,
    this.size,
    this.textAlign,
    this.maxLines,
    this.color,
    this.fontWeight,
    this.overflow,
    this.args,
    this.selectionColor,
    this.textDirection,
  });

  final String text;
  final TextStyle style;
  final double? size;
  final TextAlign? textAlign;
  final int? maxLines;
  final Color? color;
  final FontWeight? fontWeight;
  final TextOverflow? overflow;
  final List<String>? args;
  final Color? selectionColor;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Text(
        text,
        style: style.copyWith(
          color: color,
          fontWeight: fontWeight,
          fontSize: size,
          fontFamily: AppConfig.appFont,
        ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        textDirection: textDirection,
      ),
    );
  }
}

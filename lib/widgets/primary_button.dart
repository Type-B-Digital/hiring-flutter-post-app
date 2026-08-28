import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:news_bay/library.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    this.buttonGradient,
    this.buttonColor = AppColors.primary1,
    this.borderColor,
    this.padding,
    this.loader = const CircularProgressIndicator(strokeWidth: 2),
    this.borderRadius = 28,
    this.height = 56,
    this.textStyle = AppTextStyle.text16bold,
    this.textColor = AppColors.white,
    required this.text,
    required this.onTap,
    this.isDisabled = false,
    this.isLoading,
    this.width,
    this.textWeight,
    this.svgImage,
    this.svgImageSize = 24,
  });

  final String text;
  final VoidCallback onTap;
  final bool isDisabled;
  final TextStyle textStyle;
  final EdgeInsetsGeometry? padding;
  final ValueListenable<bool>? isLoading;
  final double borderRadius;
  final Widget? loader;
  final Color textColor;
  final FontWeight? textWeight;
  final double? width;
  final double? height;
  final Gradient? buttonGradient;
  final Color? buttonColor;
  final Color? borderColor;
  final String? svgImage;
  final double svgImageSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: buttonGradient,
        color: buttonColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          width: 2,
          color: borderColor ?? buttonColor ?? AppColors.transparentBlack,
          style: BorderStyle.solid,
        ),
      ),
      padding: padding,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            padding: padding,
            child: Row(
              spacing: 8,
              mainAxisSize: .min,
              children: [
                if (svgImage != null)
                  SvgPicture.asset(svgImage!, width: svgImageSize, height: svgImageSize),
                AppText(
                  key: ValueKey<String>(text),
                  text,
                  style: textStyle,
                  color: isDisabled ? textColor.withAlpha(128) : textColor,
                  fontWeight: textWeight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/utils/helper.dart';

class AppText extends StatelessWidget {
  const AppText({
    super.key,
    required this.text,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.backgroundColor,
    this.textAlign,
    this.maxLine,
    this.enableResponsive = true,
    this.enableElipsis = true,
    this.decoration,
    this.height,
    this.shadows,
    this.fontStyle,
  });

  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final Color? backgroundColor;
  final TextAlign? textAlign;
  final int? maxLine;
  final bool enableResponsive;
  final bool enableElipsis;
  final TextDecoration? decoration;
  final double? height;
  final List<Shadow>? shadows;
  final FontStyle? fontStyle;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.tr,
      textAlign: textAlign,
      maxLines: maxLine,
      textScaler: .noScaling,
      style: AppTextStyle(
        fontSize: enableResponsive
            ? getResponsive(fontSize ?? 14)
            : fontSize ?? 14,
        color: color ?? Theme.of(context).textTheme.displayMedium?.color,
        backgroundColor: backgroundColor,
        fontWeight: fontWeight ?? .w400,
        overflow: enableElipsis ? .ellipsis : null,
        decoration: decoration ?? .none,
        height: height,
        shadows: shadows,
        fontStyle: fontStyle,
      ),
    );
  }
}

final class AppFontFamily {
  const AppFontFamily._();
  static const String value = 'kantumruy_pro';
}

class AppTextStyle extends TextStyle {
  const AppTextStyle({
    super.inherit = true,
    super.color,
    super.backgroundColor,
    super.fontSize,
    super.fontWeight,
    super.fontStyle,
    super.letterSpacing,
    super.wordSpacing,
    super.textBaseline,
    super.height,
    super.leadingDistribution,
    super.locale,
    super.foreground,
    super.background,
    super.shadows,
    super.fontFeatures,
    super.fontVariations,
    super.decoration,
    super.decorationColor,
    super.decorationStyle,
    super.decorationThickness,
    super.debugLabel,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    String? package,
    super.overflow,
  }) : super(fontFamily: AppFontFamily.value);
}

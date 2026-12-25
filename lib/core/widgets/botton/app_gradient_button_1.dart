import 'package:flutter/material.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AppGradientButton1 extends StatelessWidget {
  const AppGradientButton1({
    super.key,
    this.text,
    this.bgColor,
    this.child,
    this.height,
    this.radius,
    this.onTap,
    this.margin,
    this.border,
  });

  final String? text;
  final Widget? child;
  final Gradient? bgColor;
  final double? radius;
  final double? height;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: .zero,
      margin: margin,
      decoration: BoxDecoration(
        gradient: bgColor ?? GradientColors.blue(),
        borderRadius: .circular(radius ?? defaultRadius),
        border: border,
      ),
      child: ElevatedButton(
        style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: .circular(radius ?? defaultRadius),
            ),
          ),
          fixedSize: WidgetStatePropertyAll(
            Size(double.infinity, height ?? 50),
          ),
        ),
        onPressed: onTap,
        child:
            child ??
            AppText(
              text: text ?? 'Button Label',
              fontSize: 12.5,
              color: AppColors.white,
            ),
      ),
    );
  }
}

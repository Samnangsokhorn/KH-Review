import 'package:flutter/material.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.child,
    this.text,
    this.textColor,
    this.onTap,
    this.backgroundColor,
    this.height,
    this.radius,
    this.overlayColor,
  });

  final Widget? child;
  final String? text;
  final Color? textColor;
  final Color? backgroundColor;
  final double? radius;
  final double? height;
  final VoidCallback? onTap;
  final Color? overlayColor;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: Theme.of(context).elevatedButtonTheme.style!.copyWith(
        backgroundColor: WidgetStatePropertyAll(
          backgroundColor ?? AppColors.blueDarker,
        ),
        overlayColor: WidgetStatePropertyAll(
          overlayColor ?? AppColors.blueDarker.withValues(alpha: 0.03),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: .circular(radius ?? defaultRadius),
          ),
        ),
        fixedSize: WidgetStatePropertyAll(Size(double.infinity, height ?? 50)),
      ),
      onPressed: onTap,
      child:
          child ??
          AppText(
            text: text ?? 'Button Label',
            color: textColor ?? AppColors.white,
            fontSize: 13,
          ),
    );
  }
}

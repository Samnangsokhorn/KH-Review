import 'package:flutter/material.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AppGradientButton extends StatelessWidget {
  const AppGradientButton({
    super.key,
    this.child,
    this.text,
    this.textColor,
    this.backgroundColor,
    this.height,
    this.radius,
    this.onTap,
    this.margin,
    this.isDisabled = false,
  });

  final Widget? child;
  final String? text;
  final Color? textColor;
  final Gradient? backgroundColor;
  final double? radius;
  final double? height;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final resolvedRadius = radius ?? defaultRadius;

    final widget = Container(
      width: double.infinity,
      height: height,
      padding: EdgeInsets.zero,
      margin: margin,
      decoration: BoxDecoration(
        gradient: backgroundColor ?? _figmaButtonGradient(context),
        borderRadius: .circular(resolvedRadius),
      ),
      child: ElevatedButton(
        style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: .circular(resolvedRadius)),
          ),
          fixedSize: WidgetStatePropertyAll(
            Size(double.infinity, height ?? 50),
          ),
        ),
        onPressed: () {
          if (onTap != null) onTap!();
        },
        child:
            child ??
            AppText(
              text: text ?? 'Button Label',
              color:
                  textColor ??
                  AppColors.white.withValues(alpha: isDisabled ? 0.7 : 1),
              fontSize: 12.5,
            ),
      ),
    );
    return IgnorePointer(
      ignoring: isDisabled,
      child: Opacity(
        opacity: isDisabled && Theme.of(context).brightness == .light ? 0.5 : 1,
        child: widget,
      ),
    );
  }

  LinearGradient _figmaButtonGradient(BuildContext context) =>
      isDisabled && Theme.of(context).brightness == .dark
      ? LinearGradient(
          colors: [
            HexColor.fromHex('#004399').withValues(alpha: 0.2),
            HexColor.fromHex('#004399').withValues(alpha: 0.4),
            HexColor.fromHex('#004399').withValues(alpha: 0.15),
          ],
        )
      : LinearGradient(
          begin: Alignment(1.27, -1),
          end: Alignment(1.075, 3.40),
          colors: const [
            Color(0xFF00FFD8),
            Color(0xFF09E3F2),
            Color(0xFF28ABFF),
            Color(0xFF147FFF),
          ],
          stops: const [0.110397, 0.21832, 0.555354, 1],
        );
}

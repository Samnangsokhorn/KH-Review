import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.onTap,
    required this.child,
    this.width,
    this.height,
    this.radius = 8,
    this.color,
    this.border,
    this.margin,
    this.padding,
    this.isBlur = false,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double? width;
  final double? height;
  final double radius;
  final Color? color;
  final Border? border;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final bool isBlur;

  @override
  Widget build(BuildContext context) {
    final shadowDark = HexColor.fromHex('#0070FF').withValues(alpha: 0.15);
    final shadowLight = HexColor.fromHex('#0070FF').withValues(alpha: 0.08);
    final cardColor = switch (isBlur) {
      false => color ?? Theme.of(context).cardColor,
      true => (color ?? Theme.of(context).cardColor).withValues(alpha: 0.8),
    };
    final cardWidget = Container(
      width: width,
      height: height,
      margin: margin ?? .zero,
      padding: padding ?? .zero,
      decoration: BoxDecoration(
        borderRadius: .circular(radius),
        color: cardColor,
        border: border,
        boxShadow: [
          BoxShadow(
            blurStyle: .outer,
            color:
                Theme.of(context).cardTheme.shadowColor ??
                (Theme.brightnessOf(context) == .dark
                    ? shadowDark
                    : shadowLight),
            blurRadius: 15,
            offset: Offset(0, 0),
          ),
        ],
      ),
      child: child,
    );
    return GestureDetector(
      onTap: onTap,
      child: isBlur
          ? ClipRRect(
              borderRadius: .circular(radius),
              child: BackdropFilter(
                filter: .blur(sigmaX: 10, sigmaY: 10),
                child: cardWidget,
              ),
            )
          : cardWidget,
    );
  }
}

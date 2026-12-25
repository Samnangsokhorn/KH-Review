import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppDialog<T> {
  final Widget Function(BuildContext context) builder;
  final bool barrierDismissible;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final AlignmentGeometry alignment;
  final Color? barrierColor;

  const AppDialog({
    required this.builder,
    this.barrierDismissible = false,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.alignment = .center,
    this.barrierColor,
  });

  Future<T?> show() async {
    return showGeneralDialog(
      context: Get.context!,
      barrierLabel: '',
      barrierDismissible: barrierDismissible,
      transitionDuration: Duration(milliseconds: 150),
      barrierColor: barrierColor ?? const Color(0x80000000),
      pageBuilder: (context, animation, secondaryAnimation) {
        final theme = Theme.of(context);
        return Align(
          alignment: alignment,
          child: Column(
            mainAxisSize: .min,
            children: [
              Padding(
                padding: margin ?? .symmetric(horizontal: 25, vertical: 20),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: .blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      constraints: BoxConstraints(maxWidth: 500),
                      padding:
                          padding ?? .symmetric(horizontal: 30, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: .circular(12),
                        color:
                            (backgroundColor ??
                                    theme.dialogTheme.backgroundColor)
                                ?.withValues(alpha: 0.8),
                      ),
                      child: builder.call(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
            child: child,
          ),
        );
      },
    );
  }
}

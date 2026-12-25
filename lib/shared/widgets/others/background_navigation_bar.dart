import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class BackgroundNavigationBar extends StatelessWidget {
  const BackgroundNavigationBar({
    super.key,
    required this.child,
    this.isBlur = false,
    this.border,
  });

  final Widget child;
  final bool isBlur;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final widget = Container(
      padding: .only(bottom: MediaQuery.of(context).viewPadding.bottom),
      decoration: BoxDecoration(
        border: border,
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.9),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurStyle: .outer,
            blurRadius: 8,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: child,
    );

    return isBlur
        ? ClipRect(
            child: BackdropFilter(
              filter: .blur(sigmaX: 10, sigmaY: 10),
              child: widget,
            ),
          )
        : widget;
  }
}

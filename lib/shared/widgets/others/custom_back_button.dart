import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key, this.onTap, this.padding});
  final VoidCallback? onTap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: padding ?? .only(left: 6),
      onPressed: () {
        onTap?.call();
        if (onTap == null) routeBack();
      },
      tooltip: 'Back',
      icon: Icon(
        Icons.arrow_back_ios,
        color: Theme.of(context).appBarTheme.foregroundColor,
      ),
    );
  }
}

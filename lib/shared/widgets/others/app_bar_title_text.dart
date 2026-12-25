import 'package:flutter/material.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AppBarTitleText extends StatelessWidget {
  const AppBarTitleText({super.key, required this.title, this.color});

  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AppText(
      text: title,
      fontWeight: .w500,
      color: color ?? Theme.of(context).appBarTheme.foregroundColor,
      fontSize: 15,
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SeeMore1Widget extends StatelessWidget {
  const SeeMore1Widget({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            text: 'មើលបន្ថែមទៀត',
            color: AppColors.blue,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          Icon(Icons.keyboard_arrow_down, color: AppColors.blue, size: 17),
        ],
      ),
      onPressed: () {},
    );
  }
}

import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class BottomSheetIndicator extends StatelessWidget {
  const BottomSheetIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 4,
      margin: .all(5),
      decoration: BoxDecoration(
        color: AppColors.whiteDarker.withValues(alpha: 0.2),
        borderRadius: .circular(21),
      ),
    );
  }
}

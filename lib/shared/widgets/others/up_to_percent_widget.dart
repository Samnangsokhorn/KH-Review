import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class UpToPercentWidget extends StatelessWidget {
  const UpToPercentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: GradientColors.redL2(),
        borderRadius: .only(
          topRight: .circular(3),
          topLeft: .circular(12),
          bottomLeft: .circular(12),
          bottomRight: .circular(12),
        ),
      ),
      child: Padding(
        padding: const .all(7),
        child: AppText(
          text: 'រហូតដល់ 20%',
          color: AppColors.white,
          fontSize: 12,
          enableResponsive: false,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

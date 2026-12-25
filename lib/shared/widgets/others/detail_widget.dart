import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class DetailWidget extends StatelessWidget {
  const DetailWidget({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) onTap!();
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            AppText(
              text: 'ព័ត៌មានលម្អិត',
              fontSize: 14,
              color: AppColors.white,
              enableResponsive: false,
            ),
            SizedBox(width: 3),
            Icon(Icons.arrow_forward_ios, size: 13, color: AppColors.white),
          ],
        ).paddingOnly(top: 3, bottom: 3, right: 4, left: 7),
      ),
    );
  }
}

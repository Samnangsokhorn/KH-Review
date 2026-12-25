import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/loader/loading_with_logo.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SwitchAccountLoading {
  static bool _isLoading = false;
  static Future<void> show() async {
    _isLoading = true;
    return await showDialog(
      barrierColor: AppColors.transparent,
      context: Get.context!,
      useSafeArea: false,
      builder: (context) => Container(
        color: Theme.of(context).bottomSheetTheme.backgroundColor,
        child: Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              Image.asset(AssetImages.switchAccount, width: 232),
              Gap(20),
              AppText(text: 'Vanna Dalin', fontWeight: .w600, fontSize: 15),
              Gap(12),
              AppText(
                text: 'Switching to Personal Account',
                fontSize: 12,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.7),
              ),
              Gap(10),
              LoadingWithLogo(),
            ],
          ),
        ),
      ),
    );
  }

  static void hide() {
    if (!_isLoading) return;
    _isLoading = false;
    Navigator.pop(Get.context!);
  }
}

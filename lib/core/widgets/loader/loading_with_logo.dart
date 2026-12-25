import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class LoadingWithLogo extends StatelessWidget {
  const LoadingWithLogo({super.key, this.value});

  final double? value;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(AssetImages.appLogo, width: 95, height: 95),
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(width: 5, color: AppColors.whiteF1),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.flip(
                  flipX: true,
                  child: CircularProgressIndicator(
                    strokeAlign: BorderSide.strokeAlignOutside,
                    color: AppColors.whiteDarker,
                    strokeWidth: 5,
                    valueColor: AlwaysStoppedAnimation(AppColors.blue),
                    value: value,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class AppSkeletonLoading extends StatelessWidget {
  const AppSkeletonLoading({
    super.key,
    this.width,
    this.height,
    this.radius = 10,
  });

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Theme.brightnessOf(context) == .dark
          ? AppColors.white.withValues(alpha: 0.7)
          : AppColors.whiteDarker.withValues(alpha: 0.6),
      highlightColor: Theme.brightnessOf(context) == .dark
          ? AppColors.white.withValues(alpha: 0.4)
          : AppColors.whiteDarker.withValues(alpha: 0.3),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.whiteDarker.withValues(alpha: 0.1),
          borderRadius: .circular(radius),
        ),
      ),
    );
  }
}

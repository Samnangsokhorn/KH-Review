import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatShimmerLoadingWidget extends StatelessWidget {
  const ChatShimmerLoadingWidget({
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF34373D) : const Color(0xFFD9DEE5),
      highlightColor: AppColors.white.withValues(alpha: 0.96),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

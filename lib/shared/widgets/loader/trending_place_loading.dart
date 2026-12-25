import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';

class TrendingPlaceLoading extends StatelessWidget {
  const TrendingPlaceLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: const [
          Gap(10),
          AppSkeletonLoading(height: 45, width: 30, radius: 4),
          Gap(10),
          Expanded(
            child: Column(
              spacing: 5,
              crossAxisAlignment: .start,
              children: [
                AppSkeletonLoading(width: 100, height: 18, radius: 3),
                AppSkeletonLoading(width: 70, height: 13, radius: 4),
                AppSkeletonLoading(width: 80, height: 13, radius: 4),
                AppSkeletonLoading(width: 120, height: 13, radius: 4),
              ],
            ),
          ),
          AppSkeletonLoading(width: 100, height: 120),
        ],
      ),
    );
  }
}

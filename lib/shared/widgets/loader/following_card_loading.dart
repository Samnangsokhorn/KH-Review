import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';

class FollowingCardLoading extends StatelessWidget {
  const FollowingCardLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Gap(10),
        Padding(
          padding: .symmetric(horizontal: 10),
          child: Row(
            children: [
              AppSquircleClipper(
                child: AppSkeletonLoading(width: 40, height: 40),
              ),
              Gap(8),
              Column(
                crossAxisAlignment: .start,
                children: [
                  AppSkeletonLoading(width: 100, height: 15, radius: 4),
                  Gap(6),
                  AppSkeletonLoading(width: 70, height: 10, radius: 4),
                ],
              ),
            ],
          ),
        ),
        Gap(10),
        AspectRatio(
          aspectRatio: 1,
          child: AppSkeletonLoading(
            width: double.infinity,
            height: 50,
            radius: 0,
          ),
        ),
        Gap(10),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/shared/widgets/loader/verticle_place_loading.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/constant/constants.dart';

class PlaceDetailLoading extends StatelessWidget {
  const PlaceDetailLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const .vertical(top: .circular(30)),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            AppSkeletonLoading(
              width: .infinity,
              height: AppSize.appWidth / placeCoverAspectRatio,
            ),
            Container(
              width: .infinity,
              padding: const .all(8.0),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const .vertical(top: .circular(15)),
              ),
              child: const Column(
                crossAxisAlignment: .start,
                children: [
                  Gap(10),
                  AppSkeletonLoading(width: 300, height: 35, radius: 4),
                  Gap(10),
                  AppSkeletonLoading(width: 100, height: 20, radius: 4),
                  Gap(10),
                  AppSkeletonLoading(width: 150, height: 20, radius: 4),
                  Gap(10),
                  AppSkeletonLoading(height: 50, radius: 4),
                  Gap(10),
                  AppSkeletonLoading(height: 80, radius: 4),
                  Gap(5),
                ],
              ),
            ),
            const Padding(
              padding: .symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  AppSkeletonLoading(width: 100, height: 25, radius: 4),
                  AppSkeletonLoading(width: 100, height: 25, radius: 4),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: .horizontal,
              child: Row(
                children: List.generate(
                  5,
                  (index) => const Padding(
                    padding: .all(8.0),
                    child: AppSkeletonLoading(
                      width: 120,
                      height: 165,
                      radius: 4,
                    ),
                  ),
                ),
              ),
            ),
            const Gap(10),
            const SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Padding(
                    padding: .symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        AppSkeletonLoading(width: 100, height: 25, radius: 4),
                        AppSkeletonLoading(width: 100, height: 25, radius: 4),
                      ],
                    ),
                  ),
                  VerticlePlaceLoadingWidget(),
                  Gap(10),
                  VerticlePlaceLoadingWidget(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

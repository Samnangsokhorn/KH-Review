import 'package:flutter/material.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';

class VerticlePlaceLoadingWidget extends StatelessWidget {
  const VerticlePlaceLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: .all(10.0),
      child: IntrinsicHeight(
        child: Row(
          children: [
            AppSkeletonLoading(width: 120, height: 155),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .spaceBetween,
                children: [
                  AppSkeletonLoading(
                    width: double.infinity,
                    height: 20,
                    radius: 4,
                  ),
                  AppSkeletonLoading(width: 170, height: 20, radius: 4),
                  AppSkeletonLoading(width: 130, height: 20, radius: 4),
                  AppSkeletonLoading(width: 120, height: 20, radius: 4),
                  AppSkeletonLoading(width: 170, height: 20, radius: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

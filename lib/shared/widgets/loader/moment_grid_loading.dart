import 'package:flutter/material.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';

class MomentGridLoading extends StatelessWidget {
  const MomentGridLoading({super.key, this.count = 6});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 3,
      children: List.generate(count, (index) {
        final width = (MediaQuery.sizeOf(context).width - 15) / 2;
        return SizedBox(
          width: width,
          child: AppSkeletonLoading(height: 300, width: .infinity, radius: 6),
        );
      }),
    );
  }
}

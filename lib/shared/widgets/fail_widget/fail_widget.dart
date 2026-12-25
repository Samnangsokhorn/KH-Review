import 'package:flutter/material.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class FailureWidget extends StatelessWidget {
  const FailureWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: .min,
        children: const [
          Icon(Icons.error, color: AppColors.red, size: 30),
          SizedBox(height: 10),
          AppText(text: 'Failed to load data.', color: AppColors.red),
        ],
      ),
    );
  }
}

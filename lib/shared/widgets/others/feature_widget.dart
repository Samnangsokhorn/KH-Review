import 'package:flutter/widgets.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class FeatureWidget extends StatelessWidget {
  const FeatureWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: AppText(
          text: text,
          color: AppColors.blueDarker,
          enableResponsive: false,
          fontSize: 13,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AllWidget extends StatelessWidget {
  const AllWidget({super.key, this.onTap, this.labelColor, this.bgColor});

  final void Function()? onTap;
  final Color? labelColor;
  final Color? bgColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) onTap!();
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor ?? AppColors.lightBlue,
          borderRadius: BorderRadius.circular(35),
        ),
        child: Padding(
          padding: const .symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: .min,
            children: [
              AppText(
                text: LocaleKeys.all,
                color: labelColor ?? AppColors.black,
                fontSize: 11.5,
              ),
              const Gap(4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: getResponsive(9),
                color: labelColor ?? AppColors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

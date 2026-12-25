import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button.dart';

class TwoButtonDetail {
  final String text;
  final void Function()? onTap;
  final Color? textColor;
  final Color? bgColor;
  final Gradient? bgGradient;
  final bool isGradient;
  final double radius;
  final double height;
  final bool show;

  TwoButtonDetail({
    required this.text,
    this.onTap,
    this.textColor,
    this.bgColor,
    this.bgGradient,
    this.isGradient = false,
    this.height = 41,
    this.radius = 51,
    this.show = true,
  });
}

class RowTwoButton extends StatelessWidget {
  const RowTwoButton({
    super.key,
    required this.leftButton,
    required this.rightButton,
  });

  final TwoButtonDetail leftButton;
  final TwoButtonDetail rightButton;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leftButton.show)
          Expanded(
            child: leftButton.isGradient
                ? AppGradientButton(
                    text: checkNull(leftButton.text),
                    textColor: leftButton.textColor ?? AppColors.black,
                    backgroundColor: leftButton.bgGradient,
                    height: leftButton.height,
                    radius: leftButton.radius,
                    onTap: () {
                      if (leftButton.onTap != null) leftButton.onTap!();
                    },
                  )
                : AppButton(
                    text: checkNull(leftButton.text),
                    textColor: leftButton.textColor ?? AppColors.black,
                    backgroundColor: leftButton.bgColor ?? AppColors.whiteF2,
                    height: leftButton.height,
                    radius: leftButton.radius,
                    onTap: () {
                      if (leftButton.onTap != null) leftButton.onTap!();
                    },
                  ),
          ),
        if (leftButton.show && rightButton.show) const SizedBox(width: 10),
        Expanded(
          child: rightButton.isGradient
              ? AppGradientButton(
                  text: checkNull(rightButton.text),
                  radius: rightButton.radius,
                  height: rightButton.height,
                  textColor: rightButton.textColor,
                  onTap: () {
                    if (rightButton.onTap != null) rightButton.onTap!();
                  },
                )
              : AppButton(
                  text: checkNull(rightButton.text),
                  radius: rightButton.radius,
                  height: rightButton.height,
                  textColor: rightButton.textColor,
                  backgroundColor: rightButton.bgColor,
                  onTap: () {
                    if (rightButton.onTap != null) rightButton.onTap!();
                  },
                ),
        ),
      ],
    );
  }
}

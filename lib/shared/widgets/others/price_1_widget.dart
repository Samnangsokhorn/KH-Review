import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class Price1Widget extends StatelessWidget {
  const Price1Widget({
    super.key,
    this.realPriceFontSize = 20,
    this.enableResponsive = true,
    this.isDiscount = false,
  });

  final double realPriceFontSize;
  final bool enableResponsive;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (isDiscount)
          Text(
            '\$20 ',
            style: AppTextStyle(
              color: AppColors.whiteDarker,
              decoration: TextDecoration.lineThrough,
              fontSize: enableResponsive ? getResponsive(14) : 14,
            ),
          ),
        AppText(
          text: '\$',
          color: isDiscount ? AppColors.red : AppColors.whiteDarker,
          enableResponsive: enableResponsive,
        ),
        SizedBox(width: 2),
        AppText(
          text: '5.80',
          fontSize: realPriceFontSize,
          fontWeight: FontWeight.w600,
          color: isDiscount ? AppColors.red : AppColors.black,
          enableResponsive: enableResponsive,
        ),
      ],
    );
  }
}

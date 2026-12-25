import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/review/models/review_model.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class AverageRatingWidget extends StatelessWidget {
  const AverageRatingWidget({
    super.key,
    required this.reviewModel,
    this.enableResponsive = false,
    this.iconSize = 13,
    this.fontSize = 15,
  });

  final ReviewModel reviewModel;
  final bool enableResponsive;
  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final iSize = enableResponsive ? getResponsive(iconSize) : iconSize;
    final fSize = enableResponsive ? getResponsive(fontSize) : fontSize;
    final textColor = Theme.of(context).textTheme.displayMedium?.color;
    final star = reviewModel.star ?? 0.0;
    return Row(
      mainAxisSize: .min,
      crossAxisAlignment: .center,
      children: [
        if (reviewModel.isGoogleRating) ...[
          SvgWidget(svg: AssetSVG.google, width: iSize, height: iSize),
          const Gap(5),
        ],
        SvgWidget(
          svg: AssetSVG.star,
          color: reviewModel.isGoogleRating ? AppColors.blue : AppColors.yellow,
          width: iSize,
          height: iSize,
        ),
        const Gap(5),
        AppText(
          // text: stringAsFixed(reviewModel.star),
          text: '$star',
          fontSize: fSize,
          // color: reviewModel.isGoogleRating ? AppColors.blue : AppColors.yellow,
          color: reviewModel.isGoogleRating ? AppColors.blue : textColor,
          fontWeight: .w500,
          enableResponsive: false,
        ),
      ],
    );
  }
}

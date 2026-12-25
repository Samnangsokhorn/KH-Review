import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/review/models/individual_review_model.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SingleRatingWidget extends StatelessWidget {
  const SingleRatingWidget({
    super.key,
    required this.individualReviewModel,
    this.iconSize = 14,
    this.fontSize = 15,
    this.enableResponsive = false,
  });

  final IndividualReviewModel? individualReviewModel;
  final double iconSize;
  final double fontSize;
  final bool enableResponsive;

  @override
  Widget build(BuildContext context) {
    final iconS = enableResponsive ? getResponsive(iconSize) : iconSize;
    final fontS = enableResponsive ? getResponsive(fontSize) : fontSize;
    return Row(
      mainAxisSize: .min,
      crossAxisAlignment: .center,
      children: [
        Padding(
          padding: const .only(bottom: 2.5),
          child: SvgWidget(
            svg: AssetSVG.star,
            color: AppColors.yellow,
            width: iconS,
            height: iconS,
          ),
        ),
        const Gap(6),
        AppText(
          text: '${individualReviewModel?.star ?? 0.0}',
          fontSize: fontS,
          fontWeight: .w600,
          enableResponsive: false,
          textAlign: .center,
        ),
      ],
    );
  }
}

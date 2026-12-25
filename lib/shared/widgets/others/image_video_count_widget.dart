import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ImageVideoCountWidget extends StatelessWidget {
  const ImageVideoCountWidget({super.key, this.imageVideoCount, this.onTap});

  final int? imageVideoCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) onTap!();
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              blurStyle: BlurStyle.inner,
              blurRadius: 3.7,
              color: AppColors.black.withValues(alpha: 0.28),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppText(
                text: '${imageVideoCount ?? 0}',
                color: AppColors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(width: 5),
              SvgWidget(
                svg: AssetSVG.gallery,
                width: 17,
                height: 17,
                color: AppColors.white,
              ),
              SizedBox(width: 5),
              SvgWidget(
                svg: AssetSVG.videoPause,
                width: 13,
                height: 13,
                color: AppColors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

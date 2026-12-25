import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SeeMoreWidget extends StatelessWidget {
  const SeeMoreWidget({super.key, this.onTap, this.isExpanded = false});

  final VoidCallback? onTap;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) onTap!();
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: .circular(23),
        ),
        child: Container(
          margin: .symmetric(horizontal: 4, vertical: 4),
          padding: .symmetric(horizontal: 11, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: .circular(23),
          ),
          child: Row(
            mainAxisSize: .min,
            children: [
              AppText(
                text: isExpanded ? 'មើលតិច' : 'មើលបន្ថែម',
                color: AppColors.white,
                fontSize: 11,
              ),
              SizedBox(width: 8),
              CircleAvatar(
                radius: 10,
                backgroundColor: AppColors.white.withValues(alpha: 0.27),
                child: Transform.flip(
                  flipY: isExpanded,
                  child: SvgWidget(svg: AssetSVG.seeMore),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

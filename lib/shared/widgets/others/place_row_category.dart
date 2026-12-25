import 'package:flutter/material.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class PlaceRowCategory extends StatelessWidget {
  const PlaceRowCategory({
    super.key,
    required this.items,
    this.mainCategoryIcon,
    this.iconSize = 14,
    this.fontSize = 11.5,
    this.padding,
    this.radius = 8,
  });
  final List<String> items;
  final String? mainCategoryIcon;
  final double? iconSize;
  final double? fontSize;
  final EdgeInsets? padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? .symmetric(horizontal: 3, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: .circular(radius),
      ),
      child: RichText(
        overflow: .ellipsis,
        text: TextSpan(
          children: [
            if (mainCategoryIcon != null)
              WidgetSpan(
                alignment: .middle,
                child: Padding(
                  padding: const .only(right: 4, top: 1),
                  child: CustomCachedImage(
                    image: mainCategoryIcon!,
                    width: iconSize,
                    height: iconSize,
                  ),
                ),
              ),
            for (int i = 0; i < items.length; i++) ...[
              TextSpan(
                text: checkNull(items[i]),
                style: AppTextStyle(
                  color: AppColors.blueDarker,
                  fontSize: fontSize,
                  fontWeight: .w500,
                ),
              ),
              if (i < items.length - 1)
                WidgetSpan(
                  alignment: .middle,
                  child: Container(
                    width: 3,
                    height: 3,
                    margin: .only(left: 4, right: 4, top: 3.5),
                    decoration: BoxDecoration(
                      color: AppColors.whiteDarker.withValues(alpha: 0.5),
                      shape: .circle,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

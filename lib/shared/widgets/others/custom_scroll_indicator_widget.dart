import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class CustomScrollIndicatorWidget extends StatelessWidget {
  const CustomScrollIndicatorWidget({
    super.key,
    required this.itemCount,
    required this.scrollController,
    required this.visibleStartIndex,
    required this.visibleEndIndex,
    this.currentIndex = 0,
    this.indicatorCount = 6,
    this.indcatorWidth = 5,
    this.activeIndcatorWidth = 15,
    this.horizontalMargin = 5,
    this.startEndVisibleIndicatorSize = 3,
    this.activeColor,
    this.inActiveColor,
    this.margin,
    this.padding,
  });

  final int itemCount;
  final ScrollController scrollController;
  final int currentIndex;
  final int visibleStartIndex;
  final int visibleEndIndex;
  final int indicatorCount;
  final double indcatorWidth;
  final double activeIndcatorWidth;
  final double horizontalMargin;
  final double startEndVisibleIndicatorSize;
  final Color? activeColor;
  final Color? inActiveColor;
  final EdgeInsets? margin;
  final EdgeInsets? padding;

  double _caculateMaxWidth() => //Normal Width
      (indcatorWidth * (indicatorCount - 3)) +
      //Active Width
      activeIndcatorWidth +
      // Start and End Visible Width
      (startEndVisibleIndicatorSize * 2) +
      // all margin
      (horizontalMargin * indicatorCount);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxWidth: _caculateMaxWidth()),
      height: indcatorWidth + 3,
      margin: margin,
      padding: padding ?? .only(top: 3),
      alignment: .center,
      decoration: BoxDecoration(borderRadius: .circular(8)),
      child: SingleChildScrollView(
        scrollDirection: .horizontal,
        padding: .zero,
        physics: NeverScrollableScrollPhysics(),
        controller: scrollController,
        child: Row(
          children: List.generate(itemCount, (index) {
            bool isActive = currentIndex == index;
            bool isVisibleStartIndex = visibleStartIndex == index;
            bool isVisibleEndIndex = visibleEndIndex == index;
            return AnimatedContainer(
              duration: Duration(milliseconds: 300),
              margin: .symmetric(
                horizontal: horizontalMargin / 2,
                vertical:
                    (isVisibleStartIndex || isVisibleEndIndex) && !isActive
                    ? 1
                    : 0,
              ),
              width: isActive
                  ? activeIndcatorWidth
                  : (isVisibleStartIndex || isVisibleEndIndex) && !isActive
                  ? startEndVisibleIndicatorSize
                  : indcatorWidth,
              decoration: BoxDecoration(
                color: isActive
                    ? activeColor ?? AppColors.blue
                    : inActiveColor ?? AppColors.white,
                borderRadius: .circular(8),
              ),
            );
          }),
        ),
      ),
    );
  }
}

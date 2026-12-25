import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class TabFilledIndicatorWidget extends StatelessWidget {
  const TabFilledIndicatorWidget({
    super.key,
    required this.tabs,
    this.onTap,
    this.currentIndex = 0,
    this.isScrollable = true,
    this.tabController,
  });

  final List<String> tabs;
  final void Function(int index)? onTap;
  final int currentIndex;
  final bool isScrollable;
  final TabController? tabController;

  @override
  Widget build(BuildContext context) {
    final listTab = List.generate(
      tabs.length,
      (idx) => _neabyPlaceTabWidget(
        tabs[idx],
        isSelected: idx == currentIndex,
        onTap: () {
          onTap?.call(idx);
        },
      ),
    );
    Widget child;

    if (isScrollable) {
      child = TabBar(
        controller: tabController,
        tabs: listTab,
        isScrollable: true,
        indicator: const BoxDecoration(),
        physics: const AlwaysScrollableScrollPhysics(),
      );
    } else {
      child = Wrap(crossAxisAlignment: .start, children: listTab);
    }
    return SizedBox(width: .infinity, child: child);
  }

  Widget _neabyPlaceTabWidget(
    String text, {
    required VoidCallback onTap,
    bool isSelected = false,
    bool isLast = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blue : AppColors.whiteF8,
          borderRadius: .circular(8),
        ),
        padding: const .symmetric(horizontal: 12, vertical: 8),
        margin: .only(left: 10, right: isLast ? 10 : 0),
        child: AppText(
          text: text,
          color: isSelected ? AppColors.white : HexColor.fromHex('#6B7D94'),
          fontSize: 12,
          fontWeight: .w500,
        ),
      ),
    );
  }
}

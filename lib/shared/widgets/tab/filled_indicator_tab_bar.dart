import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class FilledIndicatorTabBar extends StatelessWidget {
  const FilledIndicatorTabBar({
    super.key,
    this.controller,
    required this.tabs,
    this.onTap,
    this.width,
  });

  final TabController? controller;
  final List<Tab> tabs;
  final void Function(int)? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .all(5),
      child: Align(
        alignment: Alignment.center,
        widthFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.brightnessOf(context) == .dark
                ? HexColor.fromHex('#0070FF').withValues(alpha: 0.16)
                : AppColors.lightBlue.withValues(alpha: 0.8),
            borderRadius: .circular(32),
          ),
          child: SizedBox(
            height: kToolbarHeight,
            width: width,
            child: Padding(
              padding: const .symmetric(horizontal: 8, vertical: 7),
              child: TabBar(
                tabs: tabs,
                controller: controller,
                isScrollable: false,
                padding: .zero,
                labelPadding: const .symmetric(horizontal: 28),
                onTap: onTap,
                indicator: BoxDecoration(
                  color:
                      Theme.of(context).tabBarTheme.indicatorColor ??
                      AppColors.blueDarker,
                  borderRadius: .circular(32),
                ),
                labelStyle: AppTextStyle(
                  fontSize: 16,
                  color: AppColors.white,
                  fontWeight: .w500,
                ),
                unselectedLabelStyle: AppTextStyle(
                  fontSize: 16,
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.7),
                  fontWeight: .w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

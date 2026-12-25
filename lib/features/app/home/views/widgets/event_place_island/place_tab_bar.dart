import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

List<(String, String)> _listTitle = [
  (AssetSVG.event, LocaleKeys.events),
  (AssetSVG.thumbUp, LocaleKeys.recommendation),
  (AssetSVG.newSVG, 'ក្បែរអ្នក'),
  // (AssetSVG.island, LocaleKeys.island),
];

class PlaceTabBar extends StatelessWidget {
  const PlaceTabBar({
    super.key,
    required this.tabController,
    this.onChanged,
    this.index = 0,
    this.onMoreTap,
  });

  final TabController tabController;
  final void Function(int index)? onChanged;
  final int index;
  final void Function(int index)? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = Theme.of(context).textTheme.displayMedium?.color;
    final shadowColor = Theme.brightnessOf(context) == .dark
        ? HexColor.fromHex('#0070FF').withValues(alpha: 0.18)
        : HexColor.fromHex('#F3F6FF');
    return Padding(
      padding: const .only(bottom: 5),
      child: TabBar(
        controller: tabController,
        onTap: (value) {
          onChanged?.call(value);
        },
        isScrollable: true,
        labelPadding: const .symmetric(horizontal: 10),
        padding: const .only(right: 8, left: 8, top: 15),
        indicator: BoxDecoration(
          color: scaffoldColor,
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 5,
              spreadRadius: 0,
              offset: const Offset(0.0, -5),
            ),
            BoxShadow(
              color: shadowColor,
              blurRadius: 5,
              spreadRadius: 0,
              offset: const Offset(5, 0),
            ),
            BoxShadow(
              color: shadowColor,
              blurRadius: 5,
              spreadRadius: 0,
              offset: const Offset(-5, 0),
            ),
            BoxShadow(
              color: scaffoldColor,
              offset: const Offset(0.0, 5),
              spreadRadius: 0,
              blurRadius: 0,
            ),
          ],
          borderRadius: const .only(
            topLeft: .circular(8),
            topRight: .circular(8),
          ),
        ),
        tabs: [
          for (int i = 0; i < _listTitle.length; i++)
            Tab(
              child: Row(
                children: [
                  SvgWidget(
                    svg: _listTitle[i].$1,
                    color: index == i
                        ? AppColors.blueDarker
                        : textColor?.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 5),
                  AppText(
                    text: _listTitle[i].$2,
                    fontWeight: .w600,
                    fontSize: 12,
                    color: index == i
                        ? AppColors.blueDarker
                        : textColor?.withValues(alpha: 0.7),
                  ),
                  // if (i != 0) ...[
                  const Gap(5),
                  IgnorePointer(
                    ignoring: i != index,
                    child: GestureDetector(
                      onTap: () {
                        onMoreTap?.call(i);
                      },
                      child: Container(
                        padding: const .all(3),
                        decoration: BoxDecoration(
                          color: index == i
                              ? AppColors.blueDarker.withValues(alpha: 0.09)
                              : textColor?.withValues(alpha: 0.09),

                          shape: .circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: index == i
                              ? AppColors.blueDarker
                              : textColor?.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                  // ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

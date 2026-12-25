import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class DirectionHeader extends StatelessWidget {
  const DirectionHeader({super.key, required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(top: AppSize.st + 10),
      child: Obx(() {
        if (!c.isDirection) return const SizedBox.shrink();
        final swapped = c.reversed.value;
        final placeName = c.selected.value?.name ?? '';

        final top = swapped ? placeName : 'Your location';
        final bottom = !swapped ? placeName : 'Your location';

        final colorTop = swapped ? AppColors.red : AppColors.blue;
        final colorBottom = !swapped ? AppColors.red : AppColors.blue;

        return Container(
          margin: const .fromLTRB(10, 8, 10, 0),
          height: 100,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: .circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Gap(15),
              Padding(
                padding: const .symmetric(vertical: 18),
                child: Column(
                  children: [
                    _dot(color: colorTop),
                    Expanded(child: _verticalDash()),
                    _dot(color: colorBottom),
                  ],
                ),
              ),
              const Gap(10),
              Expanded(
                child: Padding(
                  padding: const .symmetric(vertical: 10),
                  child: Column(
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .start,
                    children: [
                      AppText(
                        text: top,
                        fontSize: 14,
                        color: AppColors.blue,
                        enableResponsive: false,
                      ),
                      Divider(
                        height: 30,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.1),
                      ),
                      AppText(
                        text: bottom,
                        fontSize: 14,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.65),
                        enableResponsive: false,
                      ),
                    ],
                  ),
                ),
              ),

              const Gap(10),
              GestureDetector(
                onTap: c.swapEndpoints,
                child: Material(
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.02),
                  shape: RoundedRectangleBorder(borderRadius: .circular(14)),
                  child: const Padding(
                    padding: .all(12.0),
                    child: SvgWidget(svg: AssetSVG.arrowUpDown),
                  ),
                ),
              ),
              const Gap(15),
            ],
          ),
        );
      }),
    );
  }

  Widget _dot({Color color = AppColors.blue}) {
    return AppCard(
      width: 17,
      height: 17,
      color: color,
      border: Border.all(color: AppColors.white, width: 3),
      child: const SizedBox.shrink(),
    );
  }

  Widget _verticalDash() {
    const double dashHeight = 4, dashGap = 2, width = 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxHeight / (dashHeight + dashGap)).floor();
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => SizedBox(
              width: width,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: .07),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

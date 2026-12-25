import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/features/app/map/views/widgets/bottom_sheet/map_style_bottom_sheet.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

class MapAction extends StatelessWidget {
  const MapAction({
    super.key,
    required this.c,
    this.showOnlyCurrentLocation = false,
  });
  final MlMapController c;
  final bool showOnlyCurrentLocation;

  @override
  Widget build(BuildContext context) {
    if (showOnlyCurrentLocation) {
      return AppCard(
        onTap: () => c.goToMyLocation(),
        width: 50,
        height: 50,
        margin: .only(bottom: 10),
        padding: .all(10),
        radius: 100,
        color: Theme.of(context).bottomSheetTheme.backgroundColor,
        child: SvgWidget(
          svg: AssetSVG.currentLocation,
          color: Theme.of(context).textTheme.displayMedium?.color,
        ),
      );
    }
    return AppCard(
      radius: 70,
      width: 50,
      margin: .only(bottom: 10),
      color: AppColors.transparent,
      child: Container(
        height: 150,
        width: 50,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: .circular(70),
        ),
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  MapStyleBottomSheet(c).show();
                },
                child: Container(
                  color: AppColors.transparent,
                  width: .infinity,
                  child: Center(
                    child: SvgWidget(
                      svg: AssetSVG.layer,
                      color: Theme.of(context).textTheme.displayMedium?.color,
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
              ),
            ),
            Divider(
              height: 0,
              indent: 10,
              endIndent: 10,
              color: Theme.of(
                context,
              ).textTheme.displayMedium?.color?.withValues(alpha: 0.3),
            ),
            Expanded(
              child: Obx(() {
                return GestureDetector(
                  onTap: () {
                    if (c.mode == .savePlace) {
                      c.openExplore();
                    } else {
                      c.openSavePlace();
                    }
                  },
                  child: Container(
                    color: AppColors.transparent,
                    width: .infinity,
                    child: Center(
                      child: SvgWidget(
                        svg: c.mode == .savePlace
                            ? AssetSVG.testSave2
                            : AssetSVG.testSave1,
                        color: Theme.of(context).textTheme.displayMedium?.color,
                        height: 18,
                      ),
                    ),
                  ),
                );
              }),
            ),
            Divider(
              height: 0,
              indent: 10,
              endIndent: 10,
              color: Theme.of(
                context,
              ).textTheme.displayMedium?.color?.withValues(alpha: 0.3),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => c.goToMyLocation(),
                child: Container(
                  color: AppColors.transparent,
                  width: .infinity,
                  child: Center(
                    child: SvgWidget(
                      svg: AssetSVG.currentLocation,
                      color: Theme.of(context).textTheme.displayMedium?.color,
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

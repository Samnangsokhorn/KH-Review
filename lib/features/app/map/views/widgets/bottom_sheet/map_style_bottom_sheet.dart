import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

class MapStyleBottomSheet extends AppBottomSheet {
  final MlMapController c;
  MapStyleBottomSheet(this.c)
    : super(
        child: Obx(() {
          return Column(
            crossAxisAlignment: .start,
            children: [
              const Gap(10),
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  const AppText(text: 'Display settings', fontWeight: .w500),
                  GestureDetector(
                    onTap: routeBack,
                    child: Container(
                      padding: const .all(4),
                      decoration: const BoxDecoration(
                        shape: .circle,
                        color: AppColors.whiteF2,
                      ),
                      child: const SvgWidget(
                        svg: AssetSVG.cancel,
                        color: AppColors.black,
                        width: 15,
                        height: 15,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(15),
              const AppText(text: 'Map types', fontWeight: .w500, fontSize: 12),
              const Gap(15),
              Row(
                spacing: 10,
                children: [
                  _child(
                    label: 'Default',
                    image:
                        'https://boundlessmaps.com/wp-content/uploads/maps/sfg/riga-50000-sfg-8c986d-preview-2.png',
                    onTap: () => c.setStyle(0),
                    isSelected: c.styleIndex.value == 0,
                  ),
                  _child(
                    label: 'Satellite',
                    image:
                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRdC3x5-xCCXjGTMUcrSOlfiLuZaI_PTpyqgOqfsiWmfJU8RBiCyswijA&s=10',
                    onTap: () => c.setStyle(1),
                    isSelected: c.styleIndex.value == 1,
                  ),
                  _child(
                    label: 'Standard',
                    image:
                        'https://static.vecteezy.com/system/resources/thumbnails/010/801/642/small/aerial-clean-top-view-of-the-night-time-city-map-with-street-and-river-001-vector.jpg',
                    onTap: () => c.setStyle(2),
                    isSelected: c.styleIndex.value == 2,
                  ),
                ],
              ),
            ],
          );
        }),
      );

  static Widget _child({
    required String label,
    required String image,
    VoidCallback? onTap,
    bool isSelected = false,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      color: AppColors.transparent,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: .all(
                width: 2.5,
                color: isSelected
                    ? AppColors.blueDarker
                    : AppColors.transparent,
              ),
              borderRadius: .circular(10),
            ),
            child: CustomCachedImage(
              width: 60,
              height: 60,
              radius: 7.5,
              image: image,
              fit: .cover,
            ),
          ),
          const Gap(10),
          AppText(
            text: label,
            fontSize: 10,
            color: isSelected ? AppColors.blueDarker : null,
          ),
        ],
      ),
    ),
  );
}

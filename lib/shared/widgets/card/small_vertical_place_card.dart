import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/place/place_detail_route.dart';
import 'package:travel_project/shared/widgets/others/place_row_category.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SmallVerticalPlaceCard extends StatelessWidget {
  const SmallVerticalPlaceCard({
    super.key,
    required this.placeModel,
    this.backgroundColor,
  });

  final Color? backgroundColor;

  final PlaceModel placeModel;

  String get primaryName {
    // if (shouldDisplayNickName) {
    //   return checkNull(placeModel?.nickName).trimLeft().trimRight();
    // }
    return (AppTranslationController.find.isENG
            ? checkNull(placeModel.nameEn)
            : checkNull(placeModel.nameKh))
        .trimLeft()
        .trimRight();
  }

  String get secondaryName {
    // if (shouldDisplayNickName) {
    //   return checkNull(placeModel?.nickName).trimLeft().trimRight();
    // }
    return (!AppTranslationController.find.isENG
            ? checkNull(placeModel.nameEn)
            : checkNull(placeModel.nameKh))
        .trimLeft()
        .trimRight();
  }

  List<String> get subCategory {
    return placeModel.subCategory
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? checkNull(e.categoryEn).trim()
                  : checkNull(e.categoryKh).trim(),
            )
            .toList() ??
        [];
  }

  List<String> get vibe {
    return placeModel.vibe
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? checkNull(e.nameEn).trim()
                  : checkNull(e.nameKh).trim(),
            )
            .toList() ??
        [];
  }

  List<String> get typeOfPlace {
    return placeModel.typeOfPlace
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? checkNull(e.nameEn).trim()
                  : checkNull(e.nameKh).trim(),
            )
            .toList() ??
        [];
  }

  List<String> get typeOfFood {
    return placeModel.typeOfFood
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? checkNull(e.nameEn).trim()
                  : checkNull(e.nameKh).trim(),
            )
            .toList() ??
        [];
  }

  String get province => AppTranslationController.find.isENG
      ? checkNull(placeModel.address?.addressDetailModel?.provinceEn)
      : checkNull(placeModel.address?.addressDetailModel?.provinceKh);

  bool get isUnavailable => placeModel.isUnavailable == true;

  bool get permanentlyClosed => placeModel.permanentlyClosed == true;

  @override
  Widget build(BuildContext context) {
    if (placeModel.id == null) return _notAvailablePlace();
    return GestureDetector(
      onTap: () => PlaceDetailRoute.go(placeModel),
      child: Container(
        height: 95,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: .circular(10),
          border: .all(
            width: 0.7,
            color: AppColors.black.withValues(alpha: 0.07),
          ),
        ),
        child: Row(
          children: [
            if (isUnavailable)
              Padding(
                padding: const .all(4.0),
                child: Stack(
                  alignment: .center,
                  children: [
                    ClipRRect(
                      borderRadius: .circular(8),
                      child: ImageFiltered(
                        imageFilter: .blur(sigmaX: 4, sigmaY: 4),
                        child: Stack(
                          children: [
                            CustomCachedImage(
                              radius: 8,
                              width: 70,
                              height: .infinity,
                              image: checkNull(placeModel.cover?.url),
                            ),
                            Positioned.fill(
                              child: Container(
                                color: AppColors.black.withValues(alpha: 0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 60,
                      padding: .symmetric(vertical: 4, horizontal: 3),
                      decoration: BoxDecoration(
                        borderRadius: .circular(4),
                        color: AppColors.black.withValues(alpha: 0.3),
                      ),
                      child: AppText(
                        text: permanentlyClosed
                            ? LocaleKeys.permanentlyClosedSlashN
                            : LocaleKeys.placeUnavailableSlashN,
                        textAlign: .center,
                        fontSize: 9,
                        fontWeight: .w500,
                        color: AppColors.white,
                        enableResponsive: false,
                        enableElipsis: false,
                      ),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const .all(4),
                child: CustomCachedImage(
                  width: 70,
                  height: .infinity,
                  radius: 7,
                  image: checkNull(placeModel.cover?.url),
                ),
              ),
            Expanded(
              child: Opacity(
                opacity: isUnavailable ? 0.5 : 1,
                child: Padding(
                  padding: const .all(5.0),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        mainAxisSize: .min,
                        children: [
                          Flexible(
                            child: AppText(
                              text: primaryName,
                              fontSize: 15,
                              fontWeight: .w600,
                              enableResponsive: false,
                            ),
                          ),
                          const Gap(5),
                          const SvgWidget(svg: AssetSVG.verified),
                        ],
                      ),
                      AppText(
                        text: secondaryName,
                        fontSize: 12,
                        fontWeight: .w600,
                        color: AppColors.whiteDarker,
                        enableResponsive: false,
                      ),
                      const Gap(5),
                      _rowSubCategoryTypeOfPlaceTypeOfFoodVibe(context),
                      const Spacer(),
                      if (province.isNotEmpty) ...[
                        _rowLocation(),
                        const Gap(2),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowSubCategoryTypeOfPlaceTypeOfFoodVibe(BuildContext context) {
    return SizedBox(
      width: .infinity,
      child: Stack(
        children: [
          SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Row(
              spacing: 5,
              children: [
                if (subCategory.isNotEmpty)
                  PlaceRowCategory(
                    radius: 4,
                    padding: const .symmetric(vertical: 2, horizontal: 4),
                    items: subCategory,
                    mainCategoryIcon: checkNull(
                      placeModel.mainCategory?.icon2d?.original,
                    ),
                  ),
                if (vibe.isNotEmpty)
                  PlaceRowCategory(
                    radius: 4,
                    items: vibe,
                    padding: const .symmetric(vertical: 2, horizontal: 4),
                  ),
                if (typeOfPlace.isNotEmpty)
                  PlaceRowCategory(
                    radius: 4,
                    items: typeOfPlace,
                    padding: const .symmetric(vertical: 2, horizontal: 4),
                  ),
                if (typeOfFood.isNotEmpty)
                  PlaceRowCategory(
                    radius: 4,
                    items: typeOfFood,
                    padding: const .symmetric(vertical: 2, horizontal: 4),
                  ),
              ],
            ),
          ),
          Positioned(
            width: 25,
            right: 0,
            bottom: 0,
            top: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: .centerLeft,
                  end: .centerRight,
                  colors: [
                    Theme.of(context).cardColor.withValues(alpha: 0),
                    Theme.of(context).cardColor.withValues(alpha: 0.65),
                    Theme.of(context).cardColor,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowLocation() => Row(
    mainAxisAlignment: .start,
    mainAxisSize: .min,
    crossAxisAlignment: .center,
    children: [
      SvgWidget(
        svg: AssetSVG.location1,
        color: HexColor.fromHex('#858585'),
        width: 13,
        height: 13,
      ),
      const Gap(4),
      Flexible(
        child: AppText(
          text: province,
          fontSize: 10,
          fontWeight: .w500,
          color: HexColor.fromHex('#858585'),
        ),
      ),
    ],
  );

  Widget _notAvailablePlace() => Container(
    height: 95,
    decoration: BoxDecoration(
      borderRadius: .circular(10),
      border: .all(width: 0.7, color: AppColors.black.withValues(alpha: 0.07)),
    ),
    child: Row(
      children: [
        Container(
          margin: const .all(4),
          height: .infinity,
          decoration: BoxDecoration(
            color: AppColors.whiteF8,
            borderRadius: .circular(7),
          ),
          child: Image.asset(AssetImages.notAvailablePlace, width: 62),
        ),
        const Gap(6),
        const Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .start,
          children: [
            AppText(
              text: 'Place not available',
              fontWeight: .w500,
              fontSize: 15,
              enableResponsive: false,
            ),
            Gap(3),
            AppText(
              text: 'This place data not available',
              color: AppColors.whiteDarker,
              fontSize: 12,
              enableResponsive: false,
            ),
          ],
        ),
      ],
    ),
  );
}

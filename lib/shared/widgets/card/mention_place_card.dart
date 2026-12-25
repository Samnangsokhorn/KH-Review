import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/place/place_detail_route.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/others/place_row_category.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/row_location_widget.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class MentionPlaceCard extends StatelessWidget {
  const MentionPlaceCard({
    super.key,
    required this.placeModel,
    this.width,
    this.margin,
    this.labelDistanceFrom,
  });

  final PlaceModel placeModel;
  final double? width;
  final EdgeInsets? margin;
  final String? labelDistanceFrom;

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

  List<String> get subCategory =>
      placeModel.subCategory
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.categoryEn)
                : checkNull(e.categoryKh),
          )
          .toList() ??
      [];

  List<String> get vibe =>
      placeModel.vibe
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.nameEn)
                : checkNull(e.nameKh),
          )
          .toList() ??
      [];

  List<String> get typeOfPlace =>
      placeModel.typeOfPlace
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.nameEn)
                : checkNull(e.nameKh),
          )
          .toList() ??
      [];

  List<String> get typeOfFood =>
      placeModel.typeOfFood
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.nameEn)
                : checkNull(e.nameKh),
          )
          .toList() ??
      [];

  String get province => AppTranslationController.find.isENG
      ? checkNull(placeModel.address?.addressDetailModel?.provinceEn)
      : checkNull(placeModel.address?.addressDetailModel?.provinceKh);

  bool get isAccommodation => placeModel.isAccommodation;

  // bool get shouldDisplayNickName => placeModel?.shouldDisplayNickname ?? false;

  bool get isUnavailable => placeModel.isUnavailable == true;

  bool get permanentlyClosed => placeModel.permanentlyClosed == true;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 13,
      width: width,
      padding: .all(3),
      margin: margin,
      onTap: () => PlaceDetailRoute.go(placeModel),
      child: Row(
        children: [
          if (isUnavailable)
            Stack(
              alignment: .center,
              children: [
                ClipRRect(
                  borderRadius: .circular(8),
                  child: ImageFiltered(
                    imageFilter: .blur(sigmaX: 4, sigmaY: 4),
                    child: Stack(
                      children: [
                        CustomCachedImage(
                          radius: 10,
                          width: 75,
                          height: 95,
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
                  width: 65,
                  padding: .all(8),
                  decoration: BoxDecoration(
                    borderRadius: .circular(6),
                    color: AppColors.black.withValues(alpha: 0.3),
                  ),
                  child: AppText(
                    text: permanentlyClosed
                        ? LocaleKeys.permanentlyClosedSlashN
                        : LocaleKeys.placeUnavailableSlashN,
                    textAlign: .center,
                    fontSize: 13,
                    fontWeight: .w500,
                    color: AppColors.white,
                    enableResponsive: false,
                    enableElipsis: false,
                  ),
                ),
              ],
            )
          else
            CustomCachedImage(
              radius: 10,
              image: checkNull(placeModel.cover?.url),
              width: 75,
              height: 95,
            ),
          const SizedBox(width: 7),
          Expanded(
            child: Opacity(
              opacity: isUnavailable ? 0.5 : 1,
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: AppText(
                          text: primaryName,
                          fontSize: 15,
                          enableResponsive: false,
                          fontWeight: FontWeight.w600,
                          enableElipsis: true,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const SvgWidget(svg: AssetSVG.verified),
                      // SizedBox(width: 5),
                      // SvgWidget(svg: AssetSVG.levelStar),
                    ],
                  ),
                  AppText(
                    text: secondaryName,
                    enableResponsive: false,
                    fontSize: 12,
                  ),
                  const Gap(6),
                  _rowSubCategoryVibeTypeOfPlaceTypeOfFood(context),
                  const Gap(6),
                  RowLocationWidget(
                    locationText:
                        province +
                        (labelDistanceFrom != null
                            ? ' | $labelDistanceFrom'
                            : ''),
                    iconColor: HexColor.fromHex('#677E9C'),
                    textColor: HexColor.fromHex('#677E9C'),
                    enableResponsive: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowSubCategoryVibeTypeOfPlaceTypeOfFood(BuildContext context) {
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
                    items: subCategory,
                    mainCategoryIcon: checkNull(
                      placeModel.mainCategory?.icon2d?.original,
                    ),
                  ),
                if (vibe.isNotEmpty) PlaceRowCategory(radius: 4, items: vibe),
                if (typeOfPlace.isNotEmpty)
                  PlaceRowCategory(radius: 4, items: typeOfPlace),
                if (typeOfFood.isNotEmpty)
                  PlaceRowCategory(radius: 4, items: typeOfFood),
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
}

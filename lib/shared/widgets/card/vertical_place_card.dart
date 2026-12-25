import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/review/models/review_model.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/others/place_row_category.dart';
import 'package:travel_project/shared/widgets/others/row_open_close_time.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/average_rating_widget.dart';
import 'package:travel_project/shared/widgets/others/row_location_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class VerticalPlaceDivider extends StatelessWidget {
  const VerticalPlaceDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 10),
      child: Divider(
        // color: AppColors.blueDarker.withValues(alpha: 0.2),
        color: AppColors.transparent,
        height: 10,
      ),
    );
  }
}

class VerticalPlaceCard extends StatelessWidget {
  const VerticalPlaceCard({
    super.key,
    this.placeModel,
    this.onTap,
    this.distanceFrom,
    this.showMore = false,
    this.onMoreTap,
  });

  final PlaceModel? placeModel;
  final VoidCallback? onTap;
  final String? distanceFrom;
  final bool showMore;
  final VoidCallback? onMoreTap;

  String get primaryName {
    // if (shouldDisplayNickName) {
    //   return checkNull(placeModel?.nickName).trimLeft().trimRight();
    // }
    return (AppTranslationController.find.isENG
            ? checkNull(placeModel?.nameEn)
            : checkNull(placeModel?.nameKh))
        .trimLeft()
        .trimRight();
  }

  String get secondaryName {
    // if (shouldDisplayNickName) {
    //   return checkNull(placeModel?.nickName).trimLeft().trimRight();
    // }
    return (!AppTranslationController.find.isENG
            ? checkNull(placeModel?.nameEn)
            : checkNull(placeModel?.nameKh))
        .trimLeft()
        .trimRight();
  }

  List<String> get subCategory =>
      placeModel?.subCategory
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.categoryEn)
                : checkNull(e.categoryKh),
          )
          .toList() ??
      [];

  List<String> get vibe =>
      placeModel?.vibe
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.nameEn)
                : checkNull(e.nameKh),
          )
          .toList() ??
      [];

  List<String> get typeOfPlace =>
      placeModel?.typeOfPlace
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.nameEn)
                : checkNull(e.nameKh),
          )
          .toList() ??
      [];

  List<String> get typeOfFood =>
      placeModel?.typeOfFood
          ?.map(
            (e) => AppTranslationController.find.isENG
                ? checkNull(e.nameEn)
                : checkNull(e.nameKh),
          )
          .toList() ??
      [];

  String get province => AppTranslationController.find.isENG
      ? checkNull(placeModel?.address?.addressDetailModel?.provinceEn)
      : checkNull(placeModel?.address?.addressDetailModel?.provinceKh);

  double get star => placeModel?.reviewModel?.star ?? 0.0;

  bool get isGoogleRating => placeModel?.reviewModel?.isGoogleRating ?? false;

  bool get isAccommodation => placeModel?.isAccommodation ?? false;

  // bool get shouldDisplayNickName => placeModel?.shouldDisplayNickname ?? false;

  bool get isUnavailable => placeModel?.isUnavailable == true;

  bool get permanentlyClosed => placeModel?.permanentlyClosed == true;

  @override
  Widget build(BuildContext context) {
    final child = Row(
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
                        radius: 8,
                        width: 120,
                        height: .infinity,
                        image: checkNull(placeModel?.cover?.url),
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
                width: 100,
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
            radius: 8,
            width: 130,
            height: .infinity,
            image: checkNull(placeModel?.cover?.url),
          ),
        const Gap(5),
        Expanded(
          child: Opacity(
            opacity: isUnavailable ? 0.5 : 1,
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        text: primaryName,
                        fontSize: 16,
                        fontWeight: .w500,
                        enableResponsive: false,
                      ),
                    ),
                    const Gap(5),
                    // SvgWidget(svg: AssetSVG.verified),
                    if (showMore) const Gap(20),
                  ],
                ),
                const Gap(2),
                AppText(
                  text: secondaryName,
                  fontSize: 13,
                  fontWeight: .w500,
                  color: AppColors.whiteDarker,
                  enableResponsive: false,
                ),
                if (star > 0) ...[
                  const Gap(5),
                  Row(
                    children: [
                      AverageRatingWidget(
                        reviewModel: placeModel?.reviewModel ?? ReviewModel(),
                        enableResponsive: false,
                      ),
                      if (!isGoogleRating)
                        AppText(
                          text:
                              '  (${stringAsFixed(placeModel?.reviewModel?.ratingQuantity)})',
                          fontSize: 13,
                          fontWeight: .w500,
                          color: HexColor.fromHex(
                            '#0B0B0B',
                          ).withValues(alpha: 0.5),
                          enableResponsive: false,
                        ),
                    ],
                  ),
                ],
                const Gap(5),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    // _trendingCard('New✨'),
                    _trendingCard('Popular🔥'),
                  ],
                ),
                const Gap(7),
                _rowSubCategoryVibeTypeOfPlaceTypeOfFood(context),
                const Gap(7),
                RowLocationWidget(
                  locationText:
                      '$province | ${DistanceUtil.format(placeModel?.distance ?? 0.0)} ${LocaleKeys.from.tr} $distanceFrom',
                  maxLines: 1,
                ),
                const Gap(7),
                if (!isAccommodation)
                  RowOpenCloseTime(placeStatusModel: placeModel?.placeStatus),
              ],
            ),
          ),
        ),
      ],
    );
    return AppCard(
      onTap: onTap,
      color: AppColors.transparent,
      margin: .symmetric(horizontal: 10),
      height: 190,
      padding: const .all(5),
      radius: 12,
      child: switch (showMore) {
        false => child,
        true => Stack(
          alignment: .topRight,
          children: [
            child,
            GestureDetector(
              onTap: onMoreTap,
              child: Container(
                width: 20,
                color: AppColors.transparent,
                padding: .all(2),
                child: Icon(
                  Icons.more_vert,
                  size: 20,
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      },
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
                      placeModel?.mainCategory?.icon2d?.original,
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

  Widget _trendingCard(String label) => ClipRRect(
    borderRadius: .circular(4),
    child: BackdropFilter(
      filter: .blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        height: 20,
        constraints: BoxConstraints(maxWidth: 65),
        padding: .symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: HexColor.fromHex('#0B0B0B').withValues(alpha: 0.08),
          borderRadius: .circular(4),
          border: .all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: AppText(
          text: label,
          fontSize: 10,
          enableResponsive: false,
          fontWeight: .w500,
        ),
      ),
    ),
  );
}

import 'package:get/get.dart';
import '../../../explore.dart';

class HighlightPlaceCard extends StatelessWidget {
  const HighlightPlaceCard({
    super.key,
    this.placeModel,
    this.onTap,
    this.distanceFrom,
    this.margin,
  });

  final PlaceModel? placeModel;
  final VoidCallback? onTap;
  final String? distanceFrom;
  final EdgeInsets? margin;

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

  // bool get shouldDisplayNickName => placeModel?.shouldDisplayNickname ?? false;

  @override
  Widget build(BuildContext context) {
    final child = Column(
      children: [
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Row(
            spacing: 5,
            children: List.generate(5, (index) {
              return CustomCachedImage(
                radius: 8,
                height: 130,
                width: 115,
                image: checkNull(placeModel?.cover?.url),
              );
            }),
          ),
        ),
        const Gap(8),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                children: [
                  Container(
                    padding: .symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: .circular(4),
                      color: AppColors.black.withValues(alpha: 0.06),
                    ),
                    child: AppText(
                      text: 'Ad',
                      enableResponsive: false,
                      fontWeight: .w600,
                      fontSize: 12,
                    ),
                  ),
                  const Gap(5),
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
                ],
              ),
              const Gap(2),
              AppText(
                text: secondaryName,
                fontSize: 13,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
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
              const Gap(3),
              _rowSubCategoryVibeTypeOfPlaceTypeOfFood(context),
              const Gap(3),
              RowLocationWidget(
                locationText:
                    '$province | ${DistanceUtil.format(placeModel?.distance ?? 0.0)} ${LocaleKeys.from.tr} $distanceFrom',
              ),
            ],
          ),
        ),
      ],
    );
    return AppCard(
      onTap: onTap,
      color: AppColors.transparent,
      height: 270,
      width: 330,
      padding: const .all(5),
      margin: margin ?? .symmetric(vertical: 10),
      radius: 12,
      child: child,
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
}

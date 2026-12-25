import '../../../explore.dart';

class TrendingAreaPlaceCard extends StatelessWidget {
  const TrendingAreaPlaceCard({
    super.key,
    required this.placeModel,
    this.width,
    this.margin,
  });

  final PlaceModel placeModel;
  final double? width;
  final EdgeInsets? margin;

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
      padding: const .all(3),
      margin: margin,
      isBlur: true,
      onTap: () => PlaceDetailRoute.go(placeModel),
      border: .all(width: 1, color: AppColors.white),
      child: IntrinsicHeight(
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
                    padding: const .all(8),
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
                  children: [
                    const Gap(5),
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
                    const Gap(3),
                    _rowSubCategoryVibeTypeOfPlaceTypeOfFood(context),
                    const Gap(3),
                    AverageRatingWidget(
                      reviewModel: placeModel.reviewModel ?? ReviewModel(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowSubCategoryVibeTypeOfPlaceTypeOfFood(BuildContext context) {
    return SizedBox(
      width: .infinity,
      child: SingleChildScrollView(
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
    );
  }
}

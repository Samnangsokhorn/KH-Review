import '../../../explore.dart';

class TrendingPlaceCard extends StatelessWidget {
  const TrendingPlaceCard({super.key, required this.trendingPlaceModel});
  final TrendingPlaceModel trendingPlaceModel;

  PlaceModel get placeModel => trendingPlaceModel.place ?? PlaceModel();

  int get rank => trendingPlaceModel.rank ?? 0;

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

  String get rankIcon {
    switch (rank) {
      case 1:
        return AssetImages.rank1;
      case 2:
        return AssetImages.rank2;
      case 3:
        return AssetImages.rank3;
      default:
        return '';
    }
  }

  double get star => placeModel.reviewModel?.star ?? 0.0;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => PlaceDetailRoute.go(placeModel),
      padding: const .all(5),
      radius: 14,
      child: IntrinsicHeight(
        child: Row(
          children: [
            const Gap(10),
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    height: 52,
                    child: Stack(
                      alignment: .center,
                      children: [
                        if (rankIcon.isNotEmpty)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Image.asset(rankIcon, width: 15, height: 15),
                          ),
                        Padding(
                          padding: .only(right: rank == 1 ? 7 : 3),
                          child: AppText(
                            text: '$rank',
                            fontWeight: .w700,
                            fontSize: 35,
                            enableResponsive: false,
                            fontStyle: .italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(15),
                  Expanded(
                    child: Padding(
                      padding: const .symmetric(vertical: 5),
                      child: Column(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .start,
                        children: [
                          AppText(
                            text: primaryName,
                            fontWeight: .w600,
                            enableResponsive: false,
                            fontSize: 16,
                          ),
                          const Gap(3),
                          AppText(
                            text: secondaryName,
                            enableResponsive: false,
                            fontSize: 13,
                            color: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.color
                                ?.withValues(alpha: 0.5),
                          ),
                          const Gap(7),
                          _rowSubCategoryVibeTypeOfPlaceTypeOfFood(context),
                          const Gap(7),
                          if (star > 0)
                            AverageRatingWidget(
                              reviewModel:
                                  placeModel.reviewModel ?? ReviewModel(),
                              enableResponsive: false,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(30),
            CustomCachedImage(
              image: checkNull(placeModel.cover?.url),
              width: 100,
              height: 100,
              radius: 12,
            ),
          ],
        ),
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
                const Gap(4),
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

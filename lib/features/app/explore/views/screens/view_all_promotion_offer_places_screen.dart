import 'package:get/get.dart';
import '../../explore.dart';

class ViewAllPromotionOfferPlacesScreen extends StatelessWidget {
  const ViewAllPromotionOfferPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppAppBar(
        title: AppBarTitleText(title: 'Promotion & Offer'),
        isBlur: true,
        centerTitle: false,
      ),
      body: ListView.separated(
        padding: .only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 10,
          bottom: MediaQuery.of(context).padding.bottom + 10,
          left: 10,
          right: 10,
        ),
        separatorBuilder: (context, index) => const Gap(10),
        itemCount: 10,
        itemBuilder: (context, index) {
          return _AnotherPromotionPlaceCard(
            placeModel: Get.find<HomeController>(
              tag: AuthenticationService.instance.currentSessionTag,
            ).listRecommendPlaces[0],
            onTap: () {},
            distanceFrom: '',
          );
        },
      ),
    );
  }
}

class _AnotherPromotionPlaceCard extends StatelessWidget {
  const _AnotherPromotionPlaceCard({
    this.placeModel,
    this.onTap,
    this.distanceFrom,
  });

  final PlaceModel? placeModel;
  final VoidCallback? onTap;
  final String? distanceFrom;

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
        Stack(
          alignment: .topLeft,
          children: [
            AspectRatio(
              aspectRatio: 3 / 1.3,
              child: CustomCachedImage(
                radius: 8,
                image: checkNull(placeModel?.cover?.url),
                fit: .cover,
              ),
            ),
            Positioned(
              left: 5,
              top: 5,
              child: BlurWrapper(
                borderRadius: .circular(21),
                blur: 15,
                child: Container(
                  padding: const .symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.9),
                    borderRadius: .circular(21),
                  ),
                  child: AverageRatingWidget(
                    reviewModel: placeModel?.reviewModel ?? ReviewModel(),
                    enableResponsive: false,
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const .all(10.0),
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
              const Gap(7),
              _rowSubCategoryVibeTypeOfPlaceTypeOfFood(context),
              const Gap(7),
              RowLocationWidget(
                locationText:
                    '$province | ${DistanceUtil.format(placeModel?.distance ?? 0.0)} ${LocaleKeys.from.tr} $distanceFrom',
              ),
              const Gap(10),
              CouponTicket(dividerFraction: 0.77),
            ],
          ),
        ),
      ],
    );
    return AppCard(
      onTap: onTap,
      color: AppColors.transparent,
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

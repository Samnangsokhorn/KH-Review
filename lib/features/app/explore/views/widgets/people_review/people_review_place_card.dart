import '../../../explore.dart';

class PeopleReviewPlaceCard extends StatelessWidget {
  const PeopleReviewPlaceCard({super.key, required this.individualReviewModel});

  final IndividualReviewModel individualReviewModel;

  PlaceModel get placeModel => individualReviewModel.placeModel ?? PlaceModel();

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

  bool get isOverallMode =>
      individualReviewModel.reviewTemplateModel?.isOverallMode ?? true;

  String get cover => checkNull(placeModel.cover?.url);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => PlaceDetailRoute.go(placeModel),
      child: Container(
        width: 312,
        height: 348,
        decoration: BoxDecoration(
          borderRadius: .circular(20),
          image: isVideoUrl(cover)
              ? null
              : DecorationImage(
                  fit: .cover,
                  image: CachedNetworkImageProvider(cover),
                ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: .circular(20),
                  gradient: LinearGradient(
                    begin: .topCenter,
                    end: .bottomCenter,
                    stops: const [0.1, 0.2, 0.3],
                    colors: [
                      AppColors.black.withValues(alpha: 0.6),
                      AppColors.black.withValues(alpha: 0.3),
                      AppColors.black.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const .all(8.0),
              child: Column(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Row(
                    children: [
                      // SquircleClipperWidget(
                      //   borderWidth: 0.5,
                      //   borderColor: AppColors.white,
                      //   child: CustomCachedImage(
                      //     width: 35,
                      //     height: 35,
                      //     image: checkNull(placeModel.cover?.url),
                      //   ),
                      // ),
                      const Gap(8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            AppText(
                              text: primaryName,
                              enableResponsive: false,
                              fontWeight: .w500,
                              color: AppColors.white,
                              fontSize: 13,
                            ),
                            AppText(
                              text: secondaryName,
                              enableResponsive: false,
                              color: AppColors.white.withValues(alpha: 0.8),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.white,
                        size: 15,
                      ),
                    ],
                  ),
                  _reviewCard(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewCard(BuildContext context, {Color? textColor}) {
    List<ReviewCriterionModel> listCriteria =
        individualReviewModel.reviewTemplateModel?.criteria ?? [];

    final comment = checkNull(individualReviewModel.comment);
    return AppCard(
      width: 310,
      radius: 14,
      height: 120,
      isBlur: true,
      onTap: () => PlaceDetailRoute.go(placeModel),
      padding: const .fromLTRB(10, 10, 10, 5),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              SquircleProfilePhoto(
                userModel: individualReviewModel.user ?? UserModel(),
                width: 20,
                height: 20,
              ),
              const Gap(5),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: AppText(
                        text: checkNull(individualReviewModel.user?.userName),
                        enableResponsive: false,
                        color: AppColors.whiteDarker.withValues(alpha: 0.6),
                      ),
                    ),
                    SizedBox(
                      height: 13,
                      child: VerticalDivider(
                        color: AppColors.whiteDarker.withValues(alpha: 0.6),
                      ),
                    ),
                    AppText(
                      text: DateUtil.formatAgo(
                        individualReviewModel.createdAt ?? DateTime.now(),
                      ),
                      enableResponsive: false,
                      color: AppColors.whiteDarker.withValues(alpha: 0.6),
                    ),
                    const Gap(25),
                  ],
                ),
              ),
              AverageRatingWidget(
                reviewModel: ReviewModel(star: individualReviewModel.star),
              ),
            ],
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: comment.isNotEmpty
                            ? Padding(
                                padding: const .only(top: 6.5),
                                child: AppText(
                                  text: comment,
                                  enableResponsive: false,
                                  textAlign: .start,
                                  maxLine: 2,
                                  fontSize: 14,
                                  height: 1.35,
                                ),
                              )
                            : Center(
                                child: AppText(
                                  text: LocaleKeys.noWritingComment,
                                  enableResponsive: false,
                                  textAlign: .start,
                                  maxLine: 2,
                                  fontSize: 14,
                                  color: AppColors.whiteDarker.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                      ),

                      if (!isOverallMode && listCriteria.isNotEmpty)
                        _rowIndivualCriterion(listCriteria, textColor),
                    ],
                  ),
                ),
                if (individualReviewModel.listMedia != null &&
                    individualReviewModel.listMedia!.isNotEmpty) ...[
                  const Gap(10),
                  Padding(
                    padding: const .only(top: 5),
                    child: _ImageWithCutoutBadge(
                      count: individualReviewModel.listMedia?.length ?? 0,
                      image: CachedNetworkImageProvider(
                        checkNull(individualReviewModel.listMedia?[0].url),
                      ),
                    ),
                  ),
                ] else
                  const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowIndivualCriterion(
    List<ReviewCriterionModel> listCriteria,
    Color? textColor,
  ) {
    return Row(
      children: List.generate(listCriteria.length, (idx) {
        return Row(
          children: [
            if (idx != 0) const Gap(10),
            Image.asset(listCriteria[idx].icon, width: 23, height: 23),
            AppText(
              text: stringAsFixed(listCriteria[idx].star, digit: 1),
              fontSize: 12,
              color: textColor?.withValues(alpha: 0.7),
              enableResponsive: false,
              fontWeight: .w600,
            ),
          ],
        );
      }),
    );
  }
}

class BadgeCutoutClipper extends CustomClipper<Path> {
  BadgeCutoutClipper({
    required this.badgeSize,
    this.badgeOffset = const Offset(
      -4,
      4,
    ), // from image's bottom-left; negative x / positive y = outside
    this.gap = 3, // transparent ring around the badge
    this.imageRadius = 12,
    this.badgeRadius = 8,
  });

  final Size badgeSize;
  final Offset badgeOffset;
  final double gap;
  final double imageRadius;
  final double badgeRadius;

  Rect badgeRect(Size imageSize) => Rect.fromLTWH(
    badgeOffset.dx,
    imageSize.height - badgeSize.height + badgeOffset.dy,
    badgeSize.width,
    badgeSize.height,
  );

  @override
  Path getClip(Size size) {
    final imagePath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(imageRadius),
        ),
      );

    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          badgeRect(size).inflate(gap),
          Radius.circular(badgeRadius + gap),
        ),
      );

    return Path.combine(PathOperation.difference, imagePath, hole);
  }

  @override
  bool shouldReclip(covariant BadgeCutoutClipper old) =>
      old.badgeSize != badgeSize ||
      old.badgeOffset != badgeOffset ||
      old.gap != gap ||
      old.imageRadius != imageRadius ||
      old.badgeRadius != badgeRadius;
}

class _ImageWithCutoutBadge extends StatelessWidget {
  const _ImageWithCutoutBadge({required this.image, required this.count});

  final ImageProvider image;
  final int count;

  static const _badgeSize = Size(18, 18);
  static const _badgeOffset = Offset(-2, 2);

  @override
  Widget build(BuildContext context) {
    final badgeBgColor =
        Theme.of(context).textTheme.displayMedium?.color ?? AppColors.black;
    return SizedBox(
      width: 75,
      height: 75,
      child: Stack(
        clipBehavior: .none,
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: BadgeCutoutClipper(
                badgeSize: _badgeSize,
                badgeOffset: _badgeOffset,
                badgeRadius: 4,
                imageRadius: 8,
              ),
              child: Image(image: image, fit: .cover),
            ),
          ),
          Positioned(
            left: _badgeOffset.dx,
            bottom: -_badgeOffset.dy,
            child: Container(
              width: _badgeSize.width,
              height: _badgeSize.height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: .circular(4),
                gradient: LinearGradient(
                  colors: [
                    badgeBgColor.withValues(alpha: 0.9),
                    badgeBgColor.withValues(alpha: 0.7),
                    badgeBgColor.withValues(alpha: 0.4),
                  ],
                  begin: .topRight,
                  end: .bottomLeft,
                ),
              ),
              child: AppText(
                text: '$count',
                fontSize: 10,
                color: Theme.of(context).cardColor,
                enableResponsive: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

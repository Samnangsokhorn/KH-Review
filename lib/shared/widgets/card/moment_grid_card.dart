import 'package:flutter/material.dart';
import 'package:fraction/fraction.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/utils/counter_util.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/features/app/home/views/widgets/moment/moment_video_widget.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/place/place_detail_route.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/shared/widgets/image/squircle_profile_photo.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class MomentGridCard extends StatelessWidget {
  const MomentGridCard({
    super.key,
    required this.momentModel,
    required this.isInViewPort,
    required this.index,
    this.radius = 6,
    this.isWithBottomInfo = true,
    this.isWithVideo = true,
    this.onTap,
    this.isNearby = false,
  });

  final MomentModel momentModel;
  final bool isInViewPort;
  final int index;
  final double radius;
  final bool isWithBottomInfo;
  final bool isWithVideo;
  final VoidCallback? onTap;
  final bool isNearby;

  bool get isPostAsVideo => momentModel.type?.toLowerCase() == 'videopost';

  int get viewCount => momentModel.viewCount ?? 0;

  List<PlaceModel> get listMentionPlace => momentModel.mentionedPlaces ?? [];

  Fraction get fraction =>
      Fraction.fromString(momentModel.aspectRatio ?? '3/4');

  String get title => checkNull(momentModel.title).trimLeft().trimRight();

  String get description =>
      checkNull(momentModel.description).trimLeft().trimRight();

  String get distanceStr =>
      DistanceUtil.format(momentModel.placeDistanceModel?.distance ?? 0.0);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: radius,
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              if (isPostAsVideo && isWithVideo)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: 150,
                    maxHeight: (AppSize.appWidth / 2) / (3 / 4),
                  ),
                  child: MomentVideoWidget(
                    mediaPreviewModel: MediaPreviewModel(
                      url: checkNull(momentModel.cover?.url),
                      thumbnailUrl: checkNull(momentModel.cover?.thumbnail),
                    ),
                    play: isInViewPort,
                  ),
                ),
              if (isPostAsVideo && !isWithVideo)
                AspectRatio(
                  aspectRatio: 3 / 4,
                  child: CustomCachedImage(
                    width: .infinity,
                    radius: 6,
                    image: checkNull(momentModel.cover?.thumbnail),
                  ),
                ),
              if (!isPostAsVideo)
                AspectRatio(
                  aspectRatio: fraction.toDouble(),
                  child: CustomCachedImage(
                    image: checkNull(momentModel.cover?.url),
                    width: double.infinity,
                    radius: radius,
                  ),
                ),
              Positioned(
                top: 6,
                right: 6,
                child: Row(
                  children: [
                    if (isPostAsVideo)
                      const SvgWidget(svg: AssetSVG.videoWithBG),
                    if (!isPostAsVideo) ...[
                      const SvgWidget(svg: AssetSVG.videoWithBG),
                      const Gap(5),
                      const SvgWidget(svg: AssetSVG.postWithBG),
                    ],
                  ],
                ),
              ),
              if (isNearby)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 45,
                    padding: .all(6),
                    decoration: BoxDecoration(
                      borderRadius: .vertical(bottom: .circular(radius)),
                      gradient: LinearGradient(
                        begin: .topCenter,
                        end: .bottomCenter,
                        colors: [
                          AppColors.black.withValues(alpha: 0.0),
                          AppColors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: .end,
                      children: [
                        const SvgWidget(
                          svg: AssetSVG.location1,
                          color: AppColors.white,
                          width: 14,
                          height: 14,
                        ),
                        const Gap(4),
                        AppText(
                          text: distanceStr,
                          fontSize: 12,
                          enableResponsive: false,
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (isWithBottomInfo)
            Padding(
              padding: const .symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  if (title.isNotEmpty) ...[
                    const Gap(7),
                    AppText(
                      text: title,
                      fontWeight: .w500,
                      enableResponsive: false,
                      fontSize: 14,
                      maxLine: 2,
                    ),
                  ] else ...[
                    if (description.isNotEmpty) ...[
                      const Gap(7),
                      AppText(
                        text: description,
                        fontWeight: .w500,
                        enableResponsive: false,
                        fontSize: 14,
                        maxLine: 2,
                      ),
                    ],
                  ],
                  if (listMentionPlace.isNotEmpty) ...[
                    const Gap(7),
                    _buildHorizontalMentionPlaces(listMentionPlace),
                  ],
                  const Gap(8),
                  _rowUserProfileAndView(context, viewCount),
                  const Gap(8),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHorizontalMentionPlaces(List<PlaceModel> listMentionPlace) =>
      SingleChildScrollView(
        scrollDirection: .horizontal,
        child: Row(
          spacing: 6,
          children: List.generate(listMentionPlace.length, (idx) {
            final placeModel = listMentionPlace[idx];
            return GestureDetector(
              onTap: () => PlaceDetailRoute.go(placeModel),
              child: Container(
                padding: const .symmetric(vertical: 4),
                margin: const .only(left: 1.3),
                decoration: BoxDecoration(
                  color: AppColors.transparent,
                  borderRadius: .circular(6),
                ),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    AppSquircleClipper(
                      child: Container(
                        width: 15,
                        height: 15,
                        color: HexColor.fromHex('#4EA2FF'),
                        padding: const .all(3.5),
                        child: const SvgWidget(
                          svg: AssetSVG.location2,
                          color: AppColors.white,
                        ),
                      ),
                    ),

                    const Gap(4),
                    AppText(
                      text: AppTranslationController.find.isENG
                          ? checkNull(placeModel.nameEn)
                          : checkNull(placeModel.nameKh),
                      enableResponsive: false,
                      color: AppColors.blueDarker,
                      fontSize: 11,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );

  Widget _rowUserProfileAndView(BuildContext context, int viewCount) => Row(
    crossAxisAlignment: .center,
    children: [
      SquircleProfilePhoto(
        width: 17,
        height: 17,
        userModel: momentModel.postedByUser ?? UserModel(),
      ),
      const Gap(6),
      Expanded(
        child: AppText(
          text: checkNull(momentModel.postedByUser?.userName),
          color: AppColors.whiteDarker,
          enableResponsive: false,
          maxLine: 1,
          fontSize: 13,
        ),
      ),
      if (viewCount > 0) ...[
        const SvgWidget(svg: AssetSVG.eye, width: 14, height: 14),
        const Gap(4),
        AppText(
          text: CounterUtil.format(viewCount),
          enableResponsive: false,
          fontSize: 12,
          color: Theme.of(
            context,
          ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
        ),
      ],
    ],
  );
}

import 'dart:ui';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/review/models/review_model.dart';
import 'package:travel_project/services/review_store_service.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/others/place_row_category.dart';
import 'package:travel_project/core/widgets/text/app_rich_text.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class HorizontalPlaceCard extends StatefulWidget {
  const HorizontalPlaceCard({
    super.key,
    this.placeModel,
    this.isInViewPort = false,
    this.onToggleFavorite,
    this.onTap,
    this.isFirstCard = false,
    this.isLastCard = false,
    this.showDistance = true,
  });

  final PlaceModel? placeModel;
  final bool isInViewPort;
  final bool isFirstCard;
  final bool isLastCard;
  final Function(bool)? onToggleFavorite;
  final VoidCallback? onTap;
  final bool showDistance;

  @override
  State<HorizontalPlaceCard> createState() => _HorizontalPlaceCardState();
}

class _HorizontalPlaceCardState extends State<HorizontalPlaceCard> {
  PlaceModel? get placeModel => widget.placeModel;

  bool get isInViewPort => widget.isInViewPort;
  bool get isFirstCard => widget.isFirstCard;
  bool get isLastCard => widget.isLastCard;

  bool get isVideo => placeModel?.cover?.type == 'video';

  String get url => checkNull(placeModel?.cover?.url);

  bool get isVerified => false;

  CachedVideoPlayerPlus? _player;
  VideoPlayerController? get _controller => _player?.controller;
  bool _isMute = true;

  bool get displayNickName => placeModel?.shouldDisplayNickname ?? false;

  String get primaryName {
    if (displayNickName) {
      return checkNull(placeModel?.nickName).trimLeft().trimRight();
    }
    return (AppTranslationController.find.isENG
            ? checkNull(placeModel?.nameEn)
            : checkNull(placeModel?.nameKh))
        .trimLeft()
        .trimRight();
  }

  String get secondaryName {
    if (displayNickName) {
      return checkNull(placeModel?.nickName).trimLeft().trimRight();
    }
    return (!AppTranslationController.find.isENG
            ? checkNull(placeModel?.nameEn)
            : checkNull(placeModel?.nameKh))
        .trimLeft()
        .trimRight();
  }

  List<String> get subCategory {
    return placeModel?.subCategory
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? checkNull(e.categoryEn).trim()
                  : checkNull(e.categoryKh).trim(),
            )
            .toList() ??
        [];
  }

  List<String> get vibe {
    return placeModel?.vibe
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? e.nameEn.toString().trim()
                  : e.nameKh.toString().trim(),
            )
            .toList() ??
        [];
  }

  List<String> get typeOfPlace {
    return placeModel?.typeOfPlace
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? e.nameEn.toString().trim()
                  : e.nameKh.toString().trim(),
            )
            .toList() ??
        [];
  }

  List<String> get typeOfFood {
    return placeModel?.typeOfFood
            ?.map(
              (e) => AppTranslationController.find.isENG
                  ? e.nameEn.toString().trim()
                  : e.nameKh.toString().trim(),
            )
            .toList() ??
        [];
  }

  // ReviewModel? get reviewModel => placeModel?.reviewModel;
  ReviewModel? get cachedReviewModel =>
      ReviewStoreService.instance.get(checkNull(placeModel?.placeID));

  bool get isGoogleRating => cachedReviewModel?.isGoogleRating ?? false;

  @override
  void initState() {
    super.initState();
    if (isVideo) _loadPlayer();
  }

  Future<void> _loadPlayer() async {
    _player = CachedVideoPlayerPlus.networkUrl(
      Uri.parse(url),
      invalidateCacheIfOlderThan: removingCachedDuration,
    );
    try {
      _player!.initialize().then((_) {
        if (isInViewPort) {
          if (_player != null) {
            _controller!.setVolume(_isMute ? 0 : 1);
            _controller!.setLooping(true);
            _controller!.play();
          }
        }
        if (mounted) setState(() {});
      });
    } catch (_) {}
  }

  void toggleUnmute() {
    _controller!.setVolume(_isMute ? 0 : 1);
    setState(() {
      _isMute = !_isMute;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: widget.onTap,
      width: 190,
      margin: .fromLTRB(isFirstCard ? 5 : 0, 0, isLastCard ? 5 : 3, 10),
      child: Column(
        mainAxisSize: .min,
        mainAxisAlignment: .start,
        children: [
          _buildImageOrVideo(),
          _rowSubCategoryTypeOfPlaceTypeOfFoodVibe(),
          _columnPlaceName(),
          const Spacer(),
          _rowRatingAndDistance(),
          const Gap(10),
        ],
      ),
    );
  }

  Widget _buildImageOrVideo() => SizedBox(
    height: 125,
    child: Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: .circular(6),
            child: isVideo
                ? _buildVideo()
                : CustomCachedImage(image: url, radius: 5),
          ),
        ),
        if (isVideo)
          Positioned(left: 5, bottom: 5, child: _buildToggleMuteButton()),
        Positioned(
          top: 5,
          left: 5,
          child: Row(
            spacing: 4,
            children: [
              ClipRRect(
                borderRadius: .circular(4),
                child: BackdropFilter(
                  filter: .blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    height: 20,
                    constraints: const BoxConstraints(maxWidth: 65),
                    padding: const .symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: HexColor.fromHex(
                        '#202635',
                      ).withValues(alpha: 0.21),
                      borderRadius: .circular(4),
                      border: .all(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: const AppText(
                      text: 'Popular🔥',
                      fontSize: 9.5,
                      enableResponsive: false,
                      color: AppColors.white,
                      fontWeight: .w500,
                    ),
                  ),
                ),
              ),
              ClipRRect(
                borderRadius: .circular(4),
                child: BackdropFilter(
                  filter: .blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    height: 20,
                    constraints: const BoxConstraints(maxWidth: 90),
                    padding: const .symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: HexColor.fromHex(
                        '#FA3016',
                      ).withValues(alpha: 0.31),
                      borderRadius: BorderRadius.circular(4),
                      border: .all(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: const Row(
                      mainAxisSize: .min,
                      children: [
                        SvgWidget(svg: AssetSVG.discount),
                        SizedBox(width: 3),
                        Flexible(
                          child: AppText(
                            text: 'Up to 50% off',
                            fontSize: 9.5,
                            enableResponsive: false,
                            color: AppColors.white,
                            fontWeight: .w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _rowSubCategoryTypeOfPlaceTypeOfFoodVibe() {
    return Container(
      padding: const .only(top: 3, left: 10, right: 10),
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

  Widget _columnPlaceName() => Padding(
    padding: const .symmetric(horizontal: 10, vertical: 2),
    child: Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .end,
      children: [
        Row(
          children: [
            Flexible(
              child: AppText(
                text: primaryName,
                fontSize: 15,
                fontWeight: .w500,
                enableResponsive: false,
                maxLine: 1,
              ),
            ),
            if (isVerified)
              const Padding(
                padding: EdgeInsets.only(left: 7, right: 12),
                child: SvgWidget(svg: AssetSVG.verified),
              ),
            if (!isVerified) const SizedBox(width: 12),
          ],
        ),
        const SizedBox(height: 2),
        if (!displayNickName)
          AppText(
            text: secondaryName,
            fontSize: 13,
            color: AppColors.whiteDarker,
            maxLine: 1,
            enableResponsive: false,
          ),
      ],
    ),
  );

  Widget _rowRatingAndDistance() {
    // int star = (placeModel?.reviewModel?.star ?? 0.0).floor();
    int star = (cachedReviewModel?.star ?? 0.0).floor();
    double distance = placeModel?.distance ?? 0.0;
    double ratingCount = cachedReviewModel?.ratingQuantity ?? 0.0;
    return Padding(
      padding: const .only(left: 10, right: 10, bottom: 2),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          if (star > 0)
            Row(
              mainAxisSize: .min,
              crossAxisAlignment: .center,
              children: [
                if (isGoogleRating)
                  const SvgWidget(
                    svg: AssetSVG.google,
                    width: 11.5,
                    height: 11.5,
                  ),
                const SizedBox(width: 2),
                SvgWidget(
                  svg: AssetSVG.star,
                  color: isGoogleRating ? AppColors.blue : AppColors.yellow,
                  width: 11.5,
                  height: 11.5,
                ),
                const SizedBox(width: 4),
                AppRichText(
                  textAlign: .center,
                  leftTextModel: RichTextModel(
                    // label: stringAsFixed(placeModel?.reviewModel?.star),
                    // label: '${placeModel?.reviewModel?.star ?? 0.0}',
                    label: '${cachedReviewModel?.star ?? 0.0}',
                    fontSize: 13,
                    color: isGoogleRating ? AppColors.blue : AppColors.yellow,
                    fontWeight: .w600,
                    enableResponsive: false,
                  ),
                  rightTextModel: RichTextModel(
                    label: ratingCount > 0
                        ? ' (${stringAsFixed(ratingCount)})'
                        : '',
                    fontSize: 13,
                    color: HexColor.fromHex('#0B0B0B').withValues(alpha: 0.5),
                    enableResponsive: false,
                  ),
                ),
              ],
            )
          else
            const Spacer(),
          if (distance > 0 && widget.showDistance)
            Row(
              children: [
                SvgWidget(
                  svg: AssetSVG.location1,
                  color: AppColors.black.withValues(alpha: 0.4),
                  width: 11.5,
                  height: 11.5,
                ),
                const Gap(3.5),
                AppText(
                  text: DistanceUtil.format(placeModel?.distance ?? 0.0),
                  enableResponsive: false,
                  fontSize: 12,
                  color: AppColors.black.withValues(alpha: 0.5),
                ),
              ],
            )
          else
            const Spacer(),
        ],
      ),
    );
  }

  Widget _buildToggleMuteButton() {
    return GestureDetector(
      onTap: () => toggleUnmute(),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              shape: .circle,
              color: HexColor.fromHex('#202635').withValues(alpha: 0.21),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Padding(
              padding: const .all(5.0),
              child: Image.asset(
                _isMute ? AssetImages.unmute : AssetImages.mute,
                width: 15,
                height: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideo() {
    if (_player == null || _player != null && !_player!.isInitialized) {
      return const AppLoading();
    }
    return VisibilityDetector(
      key: UniqueKey(),
      onVisibilityChanged: (info) {
        if (_player != null) {
          if (info.visibleFraction <= 0.2 && _controller!.value.isPlaying) {
            _controller!.pause();
          } else if (info.visibleFraction > 0.2 &&
              !_controller!.value.isPlaying &&
              isInViewPort) {
            _controller!.setVolume(_isMute ? 0 : 1);
            _controller!.play();
          }
        }
      },
      child: _controller != null
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

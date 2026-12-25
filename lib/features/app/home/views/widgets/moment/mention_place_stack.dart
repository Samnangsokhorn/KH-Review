import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/place/place_detail_route.dart';
import 'package:travel_project/shared/bottom_sheet/not_extended/mention_place_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:visibility_detector/visibility_detector.dart';

class MentionPlaceStack extends StatefulWidget {
  const MentionPlaceStack({
    super.key,
    required this.momentModel,
    this.onTap,
    this.onAnimated,
    this.isAnimated = false,
    this.isNearby = false,
  });

  final MomentModel momentModel;
  final VoidCallback? onTap;
  final VoidCallback? onAnimated;
  final bool isAnimated;
  final bool isNearby;

  @override
  State<MentionPlaceStack> createState() => _MentionPlaceStackState();
}

class _MentionPlaceStackState extends State<MentionPlaceStack> {
  final _visibilityKey = UniqueKey();
  AnimationController? _animationController;

  bool get _isNearby => widget.isNearby;

  bool _showDistance = false;
  bool _isCompleted = false;

  int _loopCount = 1;

  double get distance => widget.momentModel.placeDistanceModel?.distance ?? 0.0;

  String get distanceStr =>
      distance != 0.0 ? DistanceUtil.format(distance) : '';

  List<PlaceModel> get listMentionPlace =>
      widget.momentModel.mentionedPlaces ?? [];

  @override
  void initState() {
    super.initState();
    if (_isNearby) _showDistance = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController?.addStatusListener(_animationStatusListener);
    });
  }

  @override
  void dispose() {
    super.dispose();
    _animationController?.addStatusListener(_animationStatusListener);
  }

  void _animationStatusListener(AnimationStatus status) {
    if (!_isNearby || _loopCount == 3) return;
    if (status.isCompleted) {
      _loopCount++;
      if (_isNearby) {
        if (_loopCount == 2) {
          _showDistance = false;
        } else if (_loopCount == 3) {
          _showDistance = true;
        }
        if (mounted) setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.onTap != null) {
          widget.onTap?.call();
          return;
        }
        if (listMentionPlace.length > 1) {
          MentionPlaceBottomSheet.show(listMentionPlace, isNearby: _isNearby);
        } else {
          PlaceDetailRoute.go(listMentionPlace.first);
        }
      },
      child: Row(
        mainAxisAlignment: .end,
        children: [
          IgnorePointer(ignoring: _isCompleted, child: _animationBuilder()),
          VisibilityDetector(
            key: _visibilityKey,
            onVisibilityChanged: (info) {
              if (!mounted || widget.isAnimated) return;
              if (info.visibleFraction >= 0.8 && _animationController != null) {
                widget.onAnimated?.call();
                _animationController!.forward();
              }
            },
            child: Container(
              width: listMentionPlace.length > 1 ? 45 : 40,
              height: 50,
              color: AppColors.transparent,
              child: Stack(
                alignment: .bottomCenter,
                children: [
                  if (listMentionPlace.length > 1)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Transform.rotate(
                        angle: 0.2,
                        child: ClipRRect(
                          borderRadius: .circular(9),
                          child: BackdropFilter(
                            filter: .blur(sigmaX: 5, sigmaY: 5),
                            child: Container(
                              height: 36,
                              width: 36,
                              padding: const .all(1.6),
                              decoration: BoxDecoration(
                                color: AppColors.black.withValues(alpha: 0.28),
                                borderRadius: .circular(11),
                                border: .all(
                                  width: 1.6,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Container(
                    height: 36,
                    width: 36,
                    margin: .only(right: listMentionPlace.length > 1 ? 5 : 0),
                    padding: const .all(1.6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: .circular(11),
                    ),
                    child: ClipRRect(
                      borderRadius: .circular(9),
                      child: BackdropFilter(
                        filter: .blur(sigmaX: 5, sigmaY: 5),
                        child: Stack(
                          alignment: .center,
                          children: [
                            Positioned.fill(
                              child: CustomCachedImage(
                                radius: 9,
                                image: checkNull(
                                  listMentionPlace.first.cover?.url,
                                ),
                              ),
                            ),
                            SvgWidget(
                              svg: AssetSVG.location2,
                              color: AppColors.white.withValues(alpha: 0.8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _animationBuilder() {
    final child = Container(
      alignment: .centerRight,
      constraints: BoxConstraints(maxWidth: 150),
      padding: const .only(top: 6, right: 5, left: 10),
      child: Row(
        mainAxisSize: .min,
        children: [
          if (_showDistance) ...[
            const SvgWidget(
              svg: AssetSVG.location1,
              width: 12,
              height: 12,
              color: AppColors.white,
            ),
            const Gap(5),
          ],
          Flexible(
            child: AppText(
              text: switch (_showDistance) {
                true => distanceStr,
                _ =>
                  AppTranslationController.find.isENG
                      ? checkNull(listMentionPlace.first.nameEn)
                      : checkNull(listMentionPlace.first.nameKh),
              },
              color: AppColors.white,
              fontWeight: .w500,
              enableResponsive: false,
              shadows: [
                Shadow(
                  color: AppColors.black.withValues(alpha: 0.5),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (_isNearby) {
      return Stack(
        children: [
          AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: _loopCount == 1 ? child : const SizedBox.shrink(),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          Opacity(
            opacity: _loopCount > 1 ? 1 : 0,
            child: _loopCount < 3
                ? child
                      .animate(
                        autoPlay: false,
                        onInit: (controller) {
                          _animationController = controller;
                        },
                        onComplete: (controller) {
                          if (_loopCount == 3 || !_isNearby) return;
                          _animationController?.reset();
                          _animationController?.forward();
                        },
                      )
                      .slideX(
                        begin: 0.115,
                        end: 0,
                        delay: const Duration(milliseconds: 1000),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeIn,
                      )
                      .fadeIn(
                        delay: const Duration(milliseconds: 1000),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeIn,
                      )
                      .then(delay: const Duration(seconds: 2))
                      .fadeOut(curve: Curves.easeIn)
                : child
                      .animate()
                      .slideX(
                        begin: 0.115,
                        end: 0,
                        delay: const Duration(milliseconds: 1000),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeIn,
                      )
                      .fadeIn(
                        delay: const Duration(milliseconds: 1000),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeIn,
                      ),
          ),
        ],
      );
    }

    return child
        .animate(
          autoPlay: false,
          onInit: (controller) {
            _animationController = controller;
          },
          onComplete: (controller) {
            if (!_isCompleted) {
              setState(() {
                _isCompleted = true;
              });
            }
            if (_loopCount == 3 || !_isNearby) return;
            _animationController?.reset();
            _animationController?.forward();
          },
        )
        .slideX(
          begin: 0.115,
          end: 0,
          delay: const Duration(milliseconds: 1000),
          duration: const Duration(milliseconds: 500),
        )
        .fadeIn(
          delay: const Duration(milliseconds: 1000),
          duration: const Duration(milliseconds: 500),
        )
        .then(delay: const Duration(seconds: 2))
        .fadeOut();
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/features/media_viewer/media_viewer_screen.dart';
import 'package:travel_project/features/review/models/review_criterion_model.dart';
import 'package:travel_project/features/review/views/widgets/row_under_review.dart';
import 'package:travel_project/features/review/views/widgets/toggle_helpful_icon.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/review/models/review_model.dart';
import 'package:travel_project/features/user/user_profile_route.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/features/review/models/individual_review_model.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/card/small_vertical_place_card.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/shared/widgets/text/expandable_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/enum_action.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/date_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/bottom_sheet/edit_delete_bottom_sheet.dart';
import 'package:travel_project/shared/dialog/confirm_dialog.dart';
import 'package:travel_project/shared/dialog/review_report_dialog.dart';
import 'package:travel_project/shared/widgets/image/squircle_profile_photo.dart';
import 'package:travel_project/shared/widgets/others/single_rating_widget.dart';
import 'package:travel_project/core/widgets/text/app_rich_text.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import '../../../features/place/models/place_model.dart';

class ReviewCard extends StatefulWidget {
  const ReviewCard({
    super.key,
    required this.individualReviewModel,
    this.isTargeted = false,
    this.onTap,
    this.onDelete,
    this.onEdited,
    this.onToggleHelpful,
    this.onToggleExpandComment,
    this.showPlaceCard = false,
  });

  final IndividualReviewModel individualReviewModel;
  final bool isTargeted;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final void Function(ReviewModel reviewModel)? onEdited;
  final void Function(bool isExpanded)? onToggleExpandComment;
  final void Function(bool isHelpful)? onToggleHelpful;
  final bool showPlaceCard;

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isTargeted) unawaited(_controller.forward());
    _opacity = Tween<double>(
      begin: widget.isTargeted ? 0.8 : 0.0,
      end: 0.0,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get isMyReview =>
      widget.individualReviewModel.user?.sId ==
      UserService.instance.myUserModel?.sId;

  bool get isHelpFul => widget.individualReviewModel.isHelpful ?? false;

  int get helpfulCount => widget.individualReviewModel.helpfulCount ?? 0;

  bool get isEdited => widget.individualReviewModel.isEdited ?? false;

  bool get isOverallMode =>
      widget.individualReviewModel.reviewTemplateModel?.isOverallMode ?? true;

  bool get hasImage =>
      widget.individualReviewModel.listMedia != null &&
      widget.individualReviewModel.listMedia!.isNotEmpty;

  bool get isUnderReview => widget.individualReviewModel.isUnderReview;

  List<ReviewCriterionModel> get listCriteria =>
      widget.individualReviewModel.reviewTemplateModel?.criteria ?? [];

  bool get dontShowHelpful => isMyReview && helpfulCount == 0;

  int get viewCount => widget.individualReviewModel.viewCount ?? 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) {
        return AppCard(
          onTap: widget.onTap,
          radius: 10,
          padding: .zero,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: isUnderReview
                ? .fromLTRB(0, 0, 0, 10)
                : const .symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              border: .all(
                width: 1,
                color: AppColors.blue.withValues(alpha: _opacity.value),
              ),
              borderRadius: .circular(10),
            ),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                if (isUnderReview) const RowUnderReview(),
                _rowUserProfileAndRatingStar(context),
                if (!isOverallMode && listCriteria.isNotEmpty) ...[
                  const Gap(13),
                  SizedBox(width: .infinity, child: _rowIndividualCriterion()),
                ],
                if (checkNull(
                  widget.individualReviewModel.comment,
                ).isNotEmpty) ...[
                  const Gap(10),
                  Padding(
                    padding: const .symmetric(horizontal: 10),
                    child: ExpandableText(
                      isExpanded:
                          widget.individualReviewModel.isExpandedComment ??
                          false,
                      onToggleChanged: widget.onToggleExpandComment,
                      text: checkNull(widget.individualReviewModel.comment),
                      maxLines: 2,
                      textStyle: AppTextStyle(
                        fontSize: 15.5,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.9),
                      ),
                      actionTextStyle: AppTextStyle(
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.37),
                        fontWeight: .w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                if (hasImage) ...[
                  const Gap(15),
                  SingleChildScrollView(
                    scrollDirection: .horizontal,
                    child: Padding(
                      padding: const .symmetric(horizontal: 10),
                      child: Row(
                        spacing: 4,
                        children: List.generate(
                          widget.individualReviewModel.listMedia!.length,
                          (index) {
                            final media =
                                widget.individualReviewModel.listMedia![index];
                            return GestureDetector(
                              onTap: () {
                                goToMediaViewer(
                                  context,
                                  currentIndex: index,
                                  listMedia: widget
                                      .individualReviewModel
                                      .listMedia!
                                      .map(
                                        (e) => MediaPreviewModel(
                                          url: checkNull(e.url),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                              child: CustomCachedImage(
                                radius: 5,
                                image: checkNull(media.url),
                                width: 115,
                                height: 115,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
                if (widget.showPlaceCard) ...[
                  const Gap(10),
                  SmallVerticalPlaceCard(
                    placeModel:
                        widget.individualReviewModel.placeModel ?? PlaceModel(),
                  ),
                ],
                const Gap(10),
                _rowHepfulAndMoreIcon(context),
                // const Gap(10),
                // Padding(
                //   padding: const .symmetric(horizontal: 10),
                //   child: TextWidget(
                //     text: 'Replied',
                //     color: AppColors.whiteDarker,
                //     fontSize: 11,
                //   ),
                // ),
                // const Gap(15),
                // _ownerReplyCard(context),
                // const Gap(5),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _rowUserProfileAndRatingStar(BuildContext context) => Padding(
    padding: const .symmetric(horizontal: 10),
    child: IntrinsicHeight(
      child: Row(
        children: [
          SquircleProfilePhoto(
            onTap: () => UserProfileRoute.go(
              checkNull(widget.individualReviewModel.user?.sId),
            ),
            userModel: widget.individualReviewModel.user ?? UserModel(),
            width: 37,
            height: 37,
            borderColor: AppColors.whiteDarker.withValues(alpha: 0.3),
            borderWidth: 0.7,
          ),
          Expanded(
            child: Padding(
              padding: const .symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  GestureDetector(
                    onTap: () => UserProfileRoute.go(
                      checkNull(widget.individualReviewModel.user?.sId),
                    ),
                    child: Container(
                      color: AppColors.transparent,
                      child: AppRichText(
                        textAlign: .start,
                        leftTextModel: RichTextModel(
                          label: checkNull(
                            widget.individualReviewModel.user?.userName,
                          ),
                          fontWeight: .w500,
                          color: Theme.of(
                            context,
                          ).textTheme.displayMedium?.color,
                          fontSize: 13,
                        ),
                        rightTextModel: RichTextModel(
                          // label: isMe ? ' (You)' : '',
                          label: '',
                          color: Theme.of(
                            context,
                          ).textTheme.displayMedium?.color,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  AppText(
                    text:
                        (isEdited ? '${LocaleKeys.edited.tr} ' : '') +
                        DateUtil.formatAgo(
                          widget.individualReviewModel.createdAt ??
                              DateTime.now(),
                        ),
                    fontSize: 9.5,
                    color: AppColors.whiteDarker,
                    maxLine: 2,
                  ),
                ],
              ),
            ),
          ),
          if (isMyReview)
            Container(
              padding: const .symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(
                  alpha: Theme.brightnessOf(context) == .dark ? 0.5 : 0.05,
                ),
                borderRadius: .circular(13),
              ),
              child: AppText(
                text: LocaleKeys.myReview,
                enableResponsive: false,
                fontSize: 13,
                fontWeight: .w500,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
              ),
            ),
          const Gap(6),
          SingleRatingWidget(
            individualReviewModel: widget.individualReviewModel,
            enableResponsive: true,
            iconSize: 14,
            fontSize: 15,
          ),
        ],
      ),
    ),
  );

  Widget _rowIndividualCriterion() {
    return Padding(
      padding: const .only(left: 8, right: 10),
      child: Wrap(
        children: List.generate(listCriteria.length * 2 - 1, (index) {
          if (index.isOdd) {
            return Container(
              height: 13,
              width: 1,
              margin: .only(left: 7, right: 4),
              color: AppColors.whiteDarker.withValues(alpha: 0.3),
            );
          }
          final idx = index ~/ 2;
          final criterionName = checkNull(
            AppTranslationController.find.isENG
                ? listCriteria[idx].nameEn
                : listCriteria[idx].nameKh,
          );
          return _subRateWidget(
            star: stringAsFixed(listCriteria[idx].star),
            icon: listCriteria[idx].icon,
            label: criterionName,
          );
        }),
      ),
    );
  }

  Widget _subRateWidget({
    required String star,
    required String icon,
    required String label,
  }) => Row(
    mainAxisSize: .min,
    children: [
      Image.asset(icon, width: 17, height: 17),
      const Gap(3),
      AppText(text: label, fontSize: 13, enableResponsive: false),
      const Gap(3),
      AppText(
        text: star,
        fontWeight: .w600,
        enableResponsive: false,
        fontSize: 13,
      ),
    ],
  );

  Widget _rowHepfulAndMoreIcon(BuildContext context) => Padding(
    padding: const .symmetric(horizontal: 10),
    child: Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Row(
          children: [
            ToggleHelpfulIcon(
              individualReviewModel: widget.individualReviewModel,
              onToggleHelpful: widget.onToggleHelpful,
            ),
            if (!dontShowHelpful && viewCount > 0)
              Container(
                height: 15,
                width: 1,
                margin: const .symmetric(horizontal: 8),
                color: AppColors.whiteDarker.withValues(alpha: 0.4),
              ),
            if (viewCount > 0) ...[
              SvgWidget(
                svg: AssetSVG.view,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.5),
              ),
              const Gap(4),
              AppText(
                text: '$viewCount',
                fontSize: 11,
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.5),
              ),
            ],
          ],
        ),
        GestureDetector(
          onTap: () {
            if (isMyReview) {
              EditDeleteBottomSheet(
                showCancel: false,
                onEdit: () async {
                  final results =
                      await GoRoutes(
                            routeName: RouteName.reviewScreen,
                            arguments: {
                              'placeID': widget
                                  .individualReviewModel
                                  .placeModel
                                  ?.placeID,
                              'individualReviewModel':
                                  widget.individualReviewModel,
                              'reviewTemplateModel': widget
                                  .individualReviewModel
                                  .reviewTemplateModel,
                              'isEditingMode': true,
                            },
                          ).toNamed()
                          as Map<String, dynamic>?;
                  if (results?['action'] == EnumAction.update) {
                    final reviewModel = results?['reviewModel'];
                    if (reviewModel != null) widget.onEdited?.call(reviewModel);
                  }
                },
                onDelete: () async {
                  await ConfirmDialog(
                    title: LocaleKeys.titleDeleteReview,
                    description: LocaleKeys.descDeleteReview,
                    labelCancel: LocaleKeys.cancel,
                    labelOkay: LocaleKeys.okay,
                    okayColor: AppColors.red,
                    onOkay: () {
                      widget.onDelete?.call();
                    },
                    onCancel: routeBack,
                  ).show();
                },
              ).show();
            } else {
              ReviewReportDialog().show();
            }
          },
          child: Container(
            height: 22,
            color: AppColors.transparent,
            child: Icon(
              Icons.more_horiz,
              color: AppColors.whiteDarker.withValues(alpha: 0.65),
            ),
          ),
        ),
      ],
    ),
  );
}

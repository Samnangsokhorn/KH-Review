import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/review/models/individual_review_model.dart';
import 'package:travel_project/features/review/models/review_criterion_model.dart';
import 'package:travel_project/features/review/models/review_model.dart';
import 'package:travel_project/features/review/views/widgets/row_under_review.dart';
import 'package:travel_project/features/review/views/widgets/toggle_helpful_icon.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/shared/bottom_sheet/edit_delete_bottom_sheet.dart';
import 'package:travel_project/shared/dialog/confirm_dialog.dart';
import 'package:travel_project/shared/dialog/review_report_dialog.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/card/small_vertical_place_card.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/single_rating_widget.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/shared/widgets/text/expandable_text.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/enum_action.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/date_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ReviewCardInUserProfile extends StatelessWidget {
  const ReviewCardInUserProfile({
    super.key,
    required this.individualReviewModel,
    this.onEdited,
    this.onToggleHelpful,
    this.onDelete,
    this.onToggleExpandComment,
  });

  final IndividualReviewModel individualReviewModel;

  final void Function(bool isHelpful)? onToggleHelpful;
  final void Function(ReviewModel reviewModel)? onEdited;
  final void Function()? onDelete;
  final void Function(bool isExpanded)? onToggleExpandComment;

  bool get isUnderReview => individualReviewModel.isUnderReview;

  bool get isEdited => individualReviewModel.isEdited ?? false;

  List<ReviewCriterionModel> get listCriterion =>
      individualReviewModel.reviewTemplateModel?.criteria ?? [];

  bool get isOverallMode =>
      individualReviewModel.reviewTemplateModel?.isOverallMode ?? true;

  bool get isMyReview =>
      individualReviewModel.user?.sId == UserService.instance.myUserModel?.sId;

  int get helpfulCount => individualReviewModel.helpfulCount ?? 0;

  bool get dontShowHelpful => isMyReview && helpfulCount == 0;

  int get viewCount => individualReviewModel.viewCount ?? 0;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 12,
      margin: const .all(10),
      child: Stack(
        children: [
          if (isUnderReview) const RowUnderReview(),
          Padding(
            padding: const .symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                if (isUnderReview) const Gap(25),
                const Gap(10),
                _rowRatingAndMoreIcon(),
                if (!isOverallMode && listCriterion.isNotEmpty) ...[
                  const Gap(10),
                  SizedBox(width: .infinity, child: _rowCriterion()),
                ],
                if (checkNull(individualReviewModel.comment).isNotEmpty) ...[
                  const Gap(10),
                  ExpandableText(
                    isExpanded:
                        individualReviewModel.isExpandedComment ?? false,
                    onToggleChanged: onToggleExpandComment,
                    text: checkNull(individualReviewModel.comment),
                    maxLines: 2,
                    textStyle: AppTextStyle(
                      fontSize: 15.5,
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.9),
                    ),
                    actionTextStyle: AppTextStyle(
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.37),
                      fontWeight: .w600,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (individualReviewModel.listMedia != null &&
                    individualReviewModel.listMedia!.isNotEmpty) ...[
                  const Gap(15),
                  SingleChildScrollView(
                    scrollDirection: .horizontal,
                    child: Row(
                      spacing: 4,
                      children: List.generate(
                        individualReviewModel.listMedia!.length,
                        (index) {
                          final media = individualReviewModel.listMedia![index];
                          return GestureDetector(
                            onTap: () {
                              goToMediaViewer(
                                context,
                                currentIndex: index,
                                listMedia: individualReviewModel.listMedia!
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
                ],
                const Gap(10),
                Row(
                  children: [
                    ToggleHelpfulIcon(
                      individualReviewModel: individualReviewModel,
                      onToggleHelpful: onToggleHelpful,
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
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.5),
                      ),
                      const Gap(4),
                      AppText(
                        text: '$viewCount',
                        fontSize: 11,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.5),
                      ),
                    ],
                  ],
                ),
                // const Gap(10),
                // const Padding(
                //   padding: .symmetric(horizontal: 3),
                //   child: TextWidget(
                //     text: 'Replied',
                //     color: AppColors.whiteDarker,
                //     fontSize: 11,
                //   ),
                // ),
                // const Gap(15),
                // _ownerReplyCard(context),
                const Gap(10),
                SmallVerticalPlaceCard(
                  placeModel: individualReviewModel.placeModel ?? PlaceModel(),
                ),
                const Gap(10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowRatingAndMoreIcon() {
    return Padding(
      padding: const .symmetric(horizontal: 3),
      child: Row(
        children: [
          SingleRatingWidget(
            individualReviewModel: individualReviewModel,
            iconSize: 12.5,
            fontSize: 13.5,
            enableResponsive: true,
          ),
          Container(
            height: 15,
            width: 1,
            margin: const .symmetric(horizontal: 8),
            color: AppColors.whiteDarker.withValues(alpha: 0.6),
          ),
          AppText(
            text:
                (isEdited ? '${LocaleKeys.edited.tr} ' : '') +
                DateUtil.formatAgo(
                  individualReviewModel.createdAt ?? DateTime.now(),
                ),
            fontSize: 9.5,
            color: AppColors.whiteDarker,
            maxLine: 2,
          ),
          const Spacer(),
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
                                'placeID':
                                    individualReviewModel.placeModel?.placeID,
                                'individualReviewModel': individualReviewModel,
                                'reviewTemplateModel':
                                    individualReviewModel.reviewTemplateModel,
                                'isEditingMode': true,
                              },
                            ).toNamed()
                            as Map<String, dynamic>?;
                    if (results?['action'] == EnumAction.update) {
                      final reviewModel = results?['reviewModel'];
                      if (reviewModel != null) onEdited?.call(reviewModel);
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
                        onDelete?.call();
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
              color: AppColors.transparent,
              child: Icon(
                Icons.more_vert,
                color: AppColors.whiteDarker.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowCriterion() {
    return Wrap(
      children: List.generate(listCriterion.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Container(
            height: 15,
            width: 1,
            margin: const .only(left: 7, right: 4),
            color: AppColors.whiteDarker.withValues(alpha: 0.3),
          );
        }
        final idx = index ~/ 2;
        final criterionName = checkNull(
          AppTranslationController.find.isENG
              ? listCriterion[idx].nameEn
              : listCriterion[idx].nameKh,
        );
        return _subRateWidget(
          star: stringAsFixed(listCriterion[idx].star),
          icon: listCriterion[idx].icon,
          label: criterionName,
        );
      }),
    );
  }

  Widget _subRateWidget({
    required String star,
    required String icon,
    required String label,
  }) => Row(
    mainAxisSize: .min,
    children: [
      Image.asset(icon, width: 18, height: 18),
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

  // Widget _ownerReplyCard(BuildContext context) => Padding(
  //   padding: const .only(left: 50),
  //   child: Column(
  //     crossAxisAlignment: .start,
  //     children: [
  //       Row(
  //         children: [
  //           SquircleProfilePhoto(
  //             userModel: individualReviewModel.user ?? UserModel(),
  //             width: 25,
  //             height: 25,
  //             borderColor: AppColors.whiteDarker.withValues(alpha: 0.3),
  //             borderWidth: 0.7,
  //           ),
  //           const Gap(10),
  //           const Flexible(
  //             child: TextWidget(
  //               text: 'AAA Supermarket (Owner)',
  //               fontSize: 11.5,
  //               fontWeight: .w500,
  //             ),
  //           ),
  //           Container(
  //             height: 13,
  //             width: 1,
  //             margin: const .only(left: 7, right: 7),
  //             color: AppColors.whiteDarker.withValues(alpha: 0.3),
  //           ),
  //           TextWidget(
  //             // text: isEdited
  //             //     ? '${LocaleKeys.edited.tr} ${DateUtil.formatAgo(commentModel?.editedAt ?? DateTime.now())}'
  //             //     : '${LocaleKeys.posted.tr} ${DateUtil.formatAgo(commentModel?.createdAt ?? DateTime.now())}',
  //             text: DateUtil.formatAgo(
  //               individualReviewModel.createdAt ?? DateTime.now(),
  //             ),
  //             fontSize: 9.5,
  //             color: AppColors.whiteDarker,
  //             maxLine: 2,
  //           ),
  //           const Gap(10),
  //         ],
  //       ),
  //       const Gap(10),
  //       Container(
  //         padding: const .all(10),
  //         decoration: BoxDecoration(
  //           color: AppColors.blueDarker.withValues(alpha: 0.03),
  //           borderRadius: .circular(10),
  //         ),
  //         child: TextWidget(
  //           text: checkNull(individualReviewModel.comment),
  //           enableElipsis: false,
  //           fontSize: 13,
  //           color: Theme.of(
  //             context,
  //           ).textTheme.displayMedium?.color?.withValues(alpha: 0.9),
  //         ),
  //       ),
  //     ],
  //   ),
  // );
}

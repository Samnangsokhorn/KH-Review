import 'package:flutter/material.dart';
import 'package:fraction/fraction.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/network/server_response.dart';
import 'package:travel_project/features/app/home/views/widgets/moment/mention_place_stack.dart';
import 'package:travel_project/features/app/home/views/widgets/moment/moment_description_text.dart';
import 'package:travel_project/features/interactions/comment/models/comment_model.dart';
import 'package:travel_project/features/interactions/repost/horizontal_repost_avatars.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/features/moment/repository/moment_repository.dart';
import 'package:travel_project/features/moment/views/widgets/double_tap_to_heart.dart';
import 'package:travel_project/features/moment/views/widgets/view_post_detail/moment_media_preview.dart';
import 'package:travel_project/features/moment/views/widgets/view_post_detail/row_moment_interaction.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/app/home/views/widgets/moment/moment_video_widget.dart';
import 'package:travel_project/features/user/user_profile_route.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/shared/bottom_sheet/not_extended/comment_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_rich_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/date_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/bottom_sheet/post_report_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/button/follow_button.dart';
import 'package:travel_project/shared/widgets/image/squircle_profile_photo.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class MomentFeedCard extends StatefulWidget {
  const MomentFeedCard({
    super.key,
    required this.momentModel,
    this.onPageChanged,
    this.onToggleExpanded,
    this.onToggleRepost,
    this.onToggleFollow,
    this.onAnimatedMentionPlace,
    this.onLikeStatusChanged,
    this.isNearby = false,
    this.isFollowing = false,
  });

  final MomentModel momentModel;
  final void Function(int index)? onPageChanged;
  final void Function(bool isExpanded)? onToggleExpanded;
  final void Function(MomentModel momentModel)? onToggleRepost;
  final void Function(bool isFollowing)? onToggleFollow;
  final VoidCallback? onAnimatedMentionPlace;
  final void Function(bool isLiked)? onLikeStatusChanged;
  final bool isNearby;
  final bool isFollowing;

  @override
  State<MomentFeedCard> createState() => _MomentFeedCardState();
}

class _MomentFeedCardState extends State<MomentFeedCard> {
  int page = 0;

  MomentModel get momentModel => widget.momentModel;

  String get title => checkNull(momentModel.title).trimLeft().trimRight();

  String get description => checkNull(momentModel.description);

  List<PlaceModel> get listMentionedPlace => momentModel.mentionedPlaces ?? [];

  bool get isVideoPost => momentModel.isPostAsVideo;

  CommentModel? get lastComment => momentModel.lastComment;

  int get commentCount => momentModel.interactionModel?.commentCount ?? 0;

  UserModel get postedByUser => momentModel.postedByUser ?? UserModel();

  List<MediaPreviewModel> get listMedia =>
      momentModel.listMediaModel
          ?.map(
            (e) => MediaPreviewModel(
              url: checkNull(e.url),
              isMute: e.mute ?? false,
              thumbnailUrl: e.videoCoverUrl,
            ),
          )
          .toList() ??
      [];

  bool get isNearby => widget.isNearby;

  bool get isFollowing => widget.isFollowing;

  @override
  void initState() {
    page = momentModel.currentMediaIdx ?? 0;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant MomentFeedCard oldWidget) {
    if (oldWidget.momentModel.currentMediaIdx != momentModel.currentMediaIdx) {
      page = momentModel.currentMediaIdx ?? 0;
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onViewDetail,
      child: Container(
        color: AppColors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _topProfileWidget(),
            if (isVideoPost) _videoPreviewWidget() else _postPreviewWidget(),
            RowMomentInteraction(
              momentModel: momentModel,
              onToggleRepostSuccess: (momentModel, isReposted) {
                widget.onToggleRepost?.call(momentModel);
              },
              onComment: () =>
                  CommentBottomSheet.show(momentModel: momentModel),
              onToggleLikeSuccess: (momentModel) {
                bool? isLiked = momentModel.interactionModel?.isLiked;
                if (isLiked != null) {
                  widget.onLikeStatusChanged?.call(isLiked);
                }
              },
            ),
            if (title.isNotEmpty && !isVideoPost) ...[
              const Gap(2),
              Padding(
                padding: const .symmetric(horizontal: 12),
                child: AppText(
                  text: title,
                  enableElipsis: false,
                  fontWeight: .w500,
                ),
              ),
            ],
            if (description.isNotEmpty) ...[
              const Gap(4),
              MomentDescriptionText(
                momentModel: momentModel,
                padding: const .symmetric(horizontal: 12),
                onToggleExpanded: widget.onToggleExpanded,
                isExpanded: momentModel.isExpandedDesc ?? false,
              ),
            ],
            if (lastComment != null) ...[const Gap(10), _buildCommentSection()],
            const Gap(15),
          ],
        ),
      ),
    );
  }

  Widget _postPreviewWidget() {
    Fraction fraction = Fraction.fromString(momentModel.aspectRatio ?? '3/4');
    final hasIndicator = listMedia.length > 1;
    return Hero(
      tag: 'following-card-tag-${momentModel.momentID}',
      child: Stack(
        children: [
          MomentMediaPreview(
            onLikeStatusChanged: widget.onLikeStatusChanged,
            momentModel: momentModel,
            key: PageStorageKey('following_feed_media_${momentModel.momentID}'),
            aspectRatio: fraction.toDouble(),
            initialPage: page,
            onPageChanged: (index) {
              widget.onPageChanged?.call(index);
              setState(() {
                page = index;
              });
            },
            listMedia: listMedia,
            onTap: (index) {
              final uniqueKey = TagUtil.generate();
              GoRoutes(
                routeName: RouteName.viewPostMomentScreen,
                arguments: {
                  'tag': uniqueKey,
                  'momentModel': momentModel,
                  'initialPage': index,
                  'isWithHero': true,
                },
              ).toNamed();
            },
          ),
          Positioned(
            right: 10,
            bottom: hasIndicator ? 25 : 10,
            left: 10,
            height: 41,
            child: _rowRepostAndMentionedPlace(),
          ),
        ],
      ),
    );
  }

  Widget _videoPreviewWidget() => DoubleTapToHeart(
    onLike: _likeMoment,
    child: LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth,
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: 0.1),
          ),
          constraints: BoxConstraints(
            minHeight: 200,
            maxHeight: constraints.maxWidth / (3 / 4),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              MomentVideoWidget(
                mediaPreviewModel: MediaPreviewModel(
                  url: checkNull(momentModel.cover?.url),
                  thumbnailUrl: checkNull(momentModel.cover?.thumbnail),
                ),
                heroTag:
                    'following-card-tag-${checkNull(momentModel.momentID)}',
                radius: 0,
                isForeverMute: true,
                isWithHero: true,
                play: true,
                onTap: (videoPlayer) {
                  final uniqueKey = TagUtil.generate();
                  GoRoutes(
                    routeName: RouteName.noTransitionViewVideoMomentScreen,
                    arguments: {
                      'tag': uniqueKey,
                      'momentModel': momentModel,
                      'showViewDetailBottomSheet': false,
                      'initialVideoController': videoPlayer,
                      'isWithHero': true,
                    },
                  ).toNamed();
                },
              ),
              const Positioned(
                right: 10,
                top: 10,
                child: SvgWidget(svg: AssetSVG.video),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                left: 10,
                height: 41,
                child: _rowRepostAndMentionedPlace(),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _topProfileWidget() => Padding(
    padding: const .all(10),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => UserProfileRoute.go(checkNull(postedByUser.sId)),
          child: Container(
            color: AppColors.transparent,
            child: Row(
              children: [
                IgnorePointer(
                  ignoring: true,
                  child: SquircleProfilePhoto(
                    userModel: postedByUser,
                    width: 37,
                    height: 37,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: .start,
                  children: [
                    AppText(
                      text: checkNull(postedByUser.userName),
                      fontWeight: .w500,
                    ),
                    AppText(
                      text: DateUtil.formatAgo(
                        momentModel.createdAt ?? DateTime.now(),
                      ),
                      enableResponsive: false,
                      fontSize: 13,
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.4),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
        const Spacer(),
        if (!isFollowing)
          FollowButton(
            userModel: postedByUser,
            onToggleFollowStatus: widget.onToggleFollow,
          ),
        GestureDetector(
          onTap: () {
            if (momentModel.isMyMoment == true) {
              // ManageMomentBottomSheet(momentModel: momentModel).show();
            } else {
              MomentReportBottomSheet().show();
            }
          },
          child: Container(
            color: AppColors.transparent,
            width: 30,
            child: const Icon(Icons.more_vert),
          ),
        ),
      ],
    ),
  );

  Widget _rowRepostAndMentionedPlace() {
    return Row(
      children: [
        HorizontalRepostAvatars(
          momentModel: momentModel,
          tag: TagUtil.generate(),
          margin: .only(top: 8),
        ),
        if (listMentionedPlace.isNotEmpty)
          Expanded(
            child: MentionPlaceStack(
              momentModel: momentModel,
              isAnimated: momentModel.isAnimatedMentionPlace ?? false,
              onAnimated: () => widget.onAnimatedMentionPlace?.call(),
              isNearby: isNearby,
            ),
          )
        else
          const Spacer(),
      ],
    );
  }

  Widget _buildCommentSection() {
    return GestureDetector(
      onTap: () => CommentBottomSheet.show(momentModel: momentModel),
      child: Container(
        margin: const .symmetric(horizontal: 12),
        padding: const .all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == .dark
              ? AppColors.primaryDark
              : HexColor.fromHex('#F6FBFF'),
          border: .all(color: HexColor.fromHex('#DDECFF'), width: 0.5),
          borderRadius: .circular(11),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: .center,
              children: [
                AppText(
                  text: LocaleKeys.comments,
                  fontWeight: .w500,
                  fontSize: 11,
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
                ),
                const Gap(6),
                AppText(
                  text: '$commentCount',
                  fontSize: 11,
                  fontWeight: .w600,
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.25),
                ),
              ],
            ),
            const Gap(7),
            Row(
              children: [
                SquircleProfilePhoto(
                  userModel: lastComment?.commetedBy ?? UserModel(),
                  width: 23,
                  height: 23,
                ),
                const Gap(10),
                Flexible(
                  child: AppRichText(
                    textAlign: .start,
                    maxLines: 2,
                    textOverflow: .ellipsis,
                    leftTextModel: RichTextModel(
                      label:
                          '${checkNull(lastComment?.commetedBy?.nickname)} : ',
                      fontSize: 10,
                      fontWeight: .w600,
                      color: Theme.of(context).textTheme.displayMedium?.color,
                    ),
                    rightTextModel: RichTextModel(
                      fontSize: 10,
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.7),
                      fontWeight: .w400,
                      label: checkNull(lastComment?.text),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onViewDetail() {
    final uniqueKey = TagUtil.generate();
    if (momentModel.isPostAsVideo) {
      GoRoutes(
        routeName: RouteName.noTransitionViewVideoMomentScreen,
        arguments: {
          'tag': uniqueKey,
          'momentModel': momentModel,
          'showViewDetailBottomSheet': true,
        },
      ).toNamed();
    } else {
      GoRoutes(
        routeName: RouteName.viewPostMomentScreen,
        arguments: {
          'tag': uniqueKey,
          'momentModel': momentModel,
          'initialPage': 0,
          'isWithHero': true,
        },
      ).toNamed();
    }
  }

  bool get isLiked => widget.momentModel.interactionModel?.isLiked ?? false;

  final _momentRepository = MomentRepository();

  Future<void> _likeMoment() async {
    if (isLiked) return;
    try {
      widget.onLikeStatusChanged?.call(true);
      final res = await _momentRepository.momentInteractions(
        momentID: checkNull(widget.momentModel.momentID),
        actionType: 'like',
        isActive: true,
      );
      res.handle(
        onSuccess: (data) {
          final moment = data['data'] as Map<String, dynamic>?;
          if (moment != null) {
            widget.onLikeStatusChanged?.call(true);
          }
        },
      );
    } catch (_) {
      widget.onLikeStatusChanged?.call(false);
    }
  }
}

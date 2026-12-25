import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/shared/widgets/card/moment_feed_card.dart';
import 'package:travel_project/shared/widgets/fail_widget/fail_widget.dart';
import 'package:travel_project/shared/widgets/loader/following_card_loading.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/utils/extension/paging_list_extension.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class CustomScrollViewListMoment extends StatelessWidget {
  const CustomScrollViewListMoment({
    super.key,
    required this.storageKey,
    required this.pagingController,
    this.showFollowingSuggestion = true,
    this.isPrimary,
    this.physics,
    this.isNearby = false,
    this.isFollowing = false,
  });

  final String storageKey;
  final PagingController<int, MomentModel> pagingController;
  final bool showFollowingSuggestion;
  final bool? isPrimary;
  final ScrollPhysics? physics;
  final bool isNearby;
  final bool isFollowing;

  @override
  Widget build(BuildContext context) {
    return PagingListener<int, MomentModel>(
      controller: pagingController,
      builder: (context, state, fetchNextPage) {
        return CustomScrollView(
          key: PageStorageKey(storageKey),
          primary: isPrimary,
          physics: physics ?? const ClampingScrollPhysics(),
          slivers: [
            SliverOverlapInjector(
              handle: ExtendedNestedScrollView.sliverOverlapAbsorberHandleFor(
                context,
              ),
            ),
            PagedSliverList<int, MomentModel>.separated(
              state: state,
              fetchNextPage: fetchNextPage,
              builderDelegate: PagedChildBuilderDelegate<MomentModel>(
                invisibleItemsThreshold: 0,
                itemBuilder: (context, momentModel, index) {
                  return MomentFeedCard(
                    key: ValueKey(momentModel.momentID),
                    momentModel: momentModel,
                    isNearby: isNearby,
                    isFollowing: isFollowing,
                    onPageChanged: (index) {
                      replaceMomentModel(
                        momentModel.copyWith(currentMediaIdx: index),
                      );
                    },
                    onToggleExpanded: (isExpanded) {
                      replaceMomentModel(
                        momentModel.copyWith(isExpandedDesc: isExpanded),
                        fallbackIndex: index,
                      );
                    },
                    onToggleRepost: (toggleRepostedMomentModel) {
                      replaceMomentModel(
                        toggleRepostedMomentModel.copyWith(
                          currentMediaIdx: momentModel.currentMediaIdx,
                          isExpandedDesc: momentModel.isExpandedDesc,
                        ),
                        fallbackIndex: index,
                      );
                    },
                    onToggleFollow: (isFollowing) {
                      replaceMomentModel(
                        momentModel.copyWith(
                          postedByUser: momentModel.postedByUser?.copyWith(
                            relationshipModel: momentModel
                                .postedByUser
                                ?.relationshipModel
                                ?.copyWith(isFollowing: isFollowing),
                          ),
                        ),
                        fallbackIndex: index,
                      );
                    },
                    onAnimatedMentionPlace: () {
                      replaceMomentModel(
                        momentModel.copyWith(isAnimatedMentionPlace: true),
                        fallbackIndex: index,
                      );
                    },
                    onLikeStatusChanged: (newLikeStatus) {
                      bool isLiked =
                          momentModel.interactionModel?.isLiked ?? false;
                      int likeCount =
                          momentModel.interactionModel?.likeCount ?? 0;

                      int newLikeCount = 0;

                      if (newLikeStatus != isLiked) {
                        if (newLikeStatus) {
                          newLikeCount = likeCount + 1;
                        } else {
                          if (likeCount > 0) {
                            newLikeCount = likeCount - 1;
                          }
                        }
                      } else {
                        newLikeCount = likeCount;
                      }

                      replaceMomentModel(
                        momentModel.copyWith(
                          interactionModel: momentModel.interactionModel
                              ?.copyWith(
                                isLiked: newLikeStatus,
                                likeCount: newLikeCount,
                              ),
                        ),
                        fallbackIndex: index,
                      );
                    },
                  );
                },
                firstPageErrorIndicatorBuilder: (_) => const FailureWidget(),
                firstPageProgressIndicatorBuilder: (_) {
                  return Column(
                    children: List.generate(
                      2,
                      (_) => const FollowingCardLoading(),
                    ),
                  );
                },
                newPageProgressIndicatorBuilder: (_) =>
                    const Padding(padding: .all(10.0), child: AppLoading()),
                noItemsFoundIndicatorBuilder: (_) {
                  return Column(
                    mainAxisAlignment: .center,
                    children: [
                      const SizedBox(height: 20),
                      Image.asset(
                        AssetImages.emptySearch,
                        width: 180,
                        height: 180,
                      ),
                      const AppText(
                        text: 'No data.',
                        color: AppColors.whiteDarker,
                      ),
                    ],
                  );
                },
              ),
              separatorBuilder: (context, index) =>
                  const Gap(6, color: AppColors.lightBlue),
            ),
            const SliverGap(30 + kToolbarHeight * 2),
          ],
        );
      },
    );
  }

  void replaceMomentModel(MomentModel momentModel, {int? fallbackIndex}) {
    final state = pagingController.value;
    final oldPages = state.pages;

    if (oldPages == null) {
      return;
    }

    final updatedPages = oldPages.replaceById(
      updatedItem: momentModel,
      idOf: (r) => r.momentID,
      fallbackIndex: fallbackIndex,
    );

    if (updatedPages == null) {
      return;
    }

    pagingController.value = state.copyWith(pages: updatedPages);
  }
}

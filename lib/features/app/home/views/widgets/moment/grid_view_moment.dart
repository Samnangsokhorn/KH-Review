import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:scroll_spy/scroll_spy.dart';
import 'package:travel_project/features/banner/models/banner_model.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/shared/widgets/card/moment_grid_card.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/shared/widgets/fail_widget/fail_widget.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/shared/widgets/empty_widget/empty_moment_widget.dart';
import 'package:travel_project/shared/widgets/loader/moment_grid_loading.dart';
import 'package:travel_project/shared/widgets/others/banner_widget.dart';

abstract class MomentGridItem {}

class MomentBannerGridItem extends MomentGridItem {
  MomentBannerGridItem(this.banners);

  final List<BannerModel> banners;
}

class MomentModelGridItem extends MomentGridItem {
  MomentModelGridItem(this.moment);

  final MomentModel moment;
}

class GridViewMoment extends StatefulWidget {
  const GridViewMoment({
    super.key,
    required this.storageKey,
    required this.pagingController,
    this.isWithDesc = true,
    this.emptyWidget,
    this.topWidget,
    this.isPrimary,
    this.physics,
    this.onTap,
    this.isNearby = false,
  });

  final String storageKey;
  final PagingController<int, MomentGridItem> pagingController;
  final bool isWithDesc;
  final Widget? emptyWidget;
  final Widget? topWidget;
  final bool? isPrimary;
  final ScrollPhysics? physics;
  final void Function(MomentModel momentModel)? onTap;
  final bool isNearby;

  @override
  State<GridViewMoment> createState() => _GridViewMomentState();
}

class _GridViewMomentState extends State<GridViewMoment> {
  final defaultRadius = 6.0;
  final spyController = ScrollSpyController<int>();

  @override
  void dispose() {
    spyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PagingListener<int, MomentGridItem>(
      controller: widget.pagingController,
      builder: (context, state, fetchNextPage) {
        final isLoadingMore =
            state.isLoading && (state.items?.isNotEmpty ?? false);
        return ScrollSpyCustomScrollView<int>(
          key: PageStorageKey(widget.storageKey),
          primary: widget.isPrimary,
          physics: widget.physics ?? const ClampingScrollPhysics(),
          controller: spyController,
          region: ScrollSpyRegion.zone(anchor: .fraction(0.5), extentPx: 200),
          policy: .closestToAnchor(),
          slivers: [
            SliverOverlapInjector(
              handle: ExtendedNestedScrollView.sliverOverlapAbsorberHandleFor(
                context,
              ),
            ),
            if (widget.topWidget != null)
              SliverToBoxAdapter(child: widget.topWidget),
            SliverPadding(
              padding: const .symmetric(horizontal: 5),
              sliver: PagedSliverMasonryGrid.count(
                state: state,
                fetchNextPage: fetchNextPage,
                crossAxisCount: 2,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
                builderDelegate: PagedChildBuilderDelegate<MomentGridItem>(
                  invisibleItemsThreshold: 4,
                  itemBuilder: (context, item, index) {
                    if (item is MomentBannerGridItem) {
                      return BannerWidget(
                        key: const PageStorageKey('banner-key-0'),
                        images: item.banners
                            .map(
                              (e) => checkNull(
                                AppTranslationController.find.isENG
                                    ? e.image?.en?.large
                                    : e.image?.km?.large,
                              ),
                            )
                            .toList(),
                        radius: defaultRadius,
                        autoScroll: false,
                        onTap: (idx) {
                          GoRoutes(
                            routeName: RouteName.bannerDetailScreen,
                            arguments: {
                              'initIndex': idx,
                              'listBanner': item.banners,
                            },
                          ).toNamed();
                        },
                      );
                    }
                    if (item is MomentModelGridItem) {
                      return ScrollSpyItemLite<int>(
                        id: index,
                        builder: (context, isPrimary, isFocused, child) {
                          return MomentGridCard(
                            onTap: () => widget.onTap?.call(item.moment),
                            momentModel: item.moment,
                            isInViewPort: isPrimary && isFocused,
                            index: index,
                            radius: defaultRadius,
                            isWithBottomInfo: widget.isWithDesc,
                            isNearby: widget.isNearby,
                          );
                        },
                      );
                    }

                    return const SizedBox.shrink();
                  },
                  firstPageErrorIndicatorBuilder: (_) => const FailureWidget(),
                  firstPageProgressIndicatorBuilder: (_) =>
                      const MomentGridLoading(),
                  newPageProgressIndicatorBuilder: (_) =>
                      const SizedBox.shrink(),
                  noItemsFoundIndicatorBuilder: (_) =>
                      widget.emptyWidget ??
                      const EmptyMomentWidget(iconSize: 100),
                ),
              ),
            ),
            if (isLoadingMore)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const .all(10.0),
                  child: const AppLoading(),
                ),
              ),
            const SliverGap(30 + kToolbarHeight * 2),
          ],
        );
      },
    );
  }
}

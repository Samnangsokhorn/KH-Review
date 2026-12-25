import 'package:get/get.dart';
import '../../home.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>(tag: appSessionTag);
    return AppScaffold(
      body: AppRefreshIndicator(
        refreshTopPosition: 100,
        onRefresh: () async => await controller.refreshHome(),
        child: ExtendedNestedScrollView(
          key: controller.nestedKey,
          onlyOneScrollInBody: true,
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              HomeTopAppBar(),
              SliverToBoxAdapter(child: CategorySection()),
              SliverToBoxAdapter(
                child: Obx(
                  () => PlaceTabBar(
                    tabController: controller.placeSectionTabController,
                    index: controller.placeTabIndex.value,
                    onMoreTap: (index) {
                      switch (index) {
                        case 1:
                          GoRoutes(
                            routeName: RouteName.listPlaceScreen,
                            arguments: {
                              'provonceModel': controller.selectedProvince,
                            },
                          ).toNamed();
                          break;
                        case 2:
                          Get.find<BaseController>(
                            tag: appSessionTag,
                          ).animateToTab(2);
                          break;
                      }
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Obx(
                  () => PlaceSection(
                    animationController: controller.placeAnimationController,
                    index: controller.placeTabIndex.value,
                  ),
                ),
              ),
              SliverOverlapAbsorber(
                handle: ExtendedNestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverAppBar(
                  elevation: 0,
                  pinned: true,
                  primary: false,
                  toolbarHeight: 0,
                  bottom: PreferredSize(
                    preferredSize: const .fromHeight(45),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 45,
                            child: TabRoundedIndicatorWidget(
                              tabController: controller.momentTabController,
                              color: AppColors.blue,
                              labelRightPadding: 20,
                              padding: .only(left: 10, bottom: 3),
                              children: [
                                ExtendedTab(label: LocaleKeys.explore),
                                ExtendedTab(label: LocaleKeys.following),
                                ExtendedTab(label: LocaleKeys.nearBy),
                              ],
                            ),
                          ),
                        ),
                        GetBuilder<HomeController>(
                          tag: appSessionTag,
                          id: HomeStateID.exploreMoment,
                          builder: (con) {
                            if (con.isSettingAllowToPostAny) {
                              return GestureDetector(
                                onTap: () {
                                  GoRoutes(
                                    routeName: RouteName.postMomentScreen,
                                  ).toNamed();
                                },
                                child: Container(
                                  margin: .only(right: 15),
                                  width: 36,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.grey,
                                    borderRadius: .circular(8),
                                  ),
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: AppColors.white,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: controller.momentTabController,
            children: [
              GetBuilder<HomeController>(
                id: HomeStateID.exploreMoment,
                tag: appSessionTag,
                builder: (con) {
                  return GridViewMoment(
                    storageKey: 'explore_feed',
                    pagingController: con.exploreMomentPagingController,
                    onTap: (momentModel) {
                      GoRoutes(
                        routeName: RouteName.listMomentScreen,
                        arguments: {
                          'type': 'EXPLORE',
                          'targetMomentModel': momentModel,
                        },
                      ).toNamed();
                    },
                  );
                },
              ),
              GetBuilder<HomeController>(
                id: HomeStateID.followingMoment,
                tag: appSessionTag,
                builder: (con) {
                  return CustomScrollViewListMoment(
                    storageKey: 'following_feed',
                    pagingController: con.followingMomentPagingController,
                    isFollowing: true,
                  );
                },
              ),
              GetBuilder<HomeController>(
                id: HomeStateID.nearbyMoment,
                tag: appSessionTag,
                builder: (con) {
                  return GridViewMoment(
                    storageKey: 'nearyby_feed',
                    pagingController: con.nearbyMomentPagingController,
                    isNearby: true,
                    onTap: (momentModel) {
                      GoRoutes(
                        routeName: RouteName.listMomentScreen,
                        arguments: {
                          'type': 'NEARBY',
                          'targetMomentModel': momentModel,
                        },
                      ).toNamed();
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

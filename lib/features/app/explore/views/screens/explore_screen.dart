import 'package:get/get.dart';
import '../../explore.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String get currenSessionTag =>
      AuthenticationService.instance.currentSessionTag;
  late ExploreController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ExploreController(), tag: currenSessionTag);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: const ExploreAppBar(),
      body: GetBuilder<ExploreController>(
        tag: currenSessionTag,
        builder: (con) {
          return CustomScrollView(
            controller: con.scrollController,
            slivers: [
              SliverGap(MediaQuery.of(context).padding.top + 50),
              if (con.trendingCategoryStatus.isSuccess &&
                  con.listTrendingCategory.isEmpty)
                SliverToBoxAdapter(child: const SizedBox.shrink())
              else ...[
                SliverToBoxAdapter(
                  child: TitleWidget(
                    title: 'Trending places 🔥',
                    onAllTap: () {
                      if (con.trendingCategoryStatus.isInit ||
                          con.trendingCategoryStatus.isLoading) {
                        return;
                      }
                      GoRoutes(
                        routeName: RouteName.viewAllTrendingPlacesScreen,
                        arguments: {
                          'selectedCategoryModel': con.selectedCategoryModel,
                          'listTrendingCategory': con.listTrendingCategory,
                        },
                      ).toNamed();
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .symmetric(horizontal: 10),
                    child: AppText(
                      text: 'Places getting the most attention right now.',
                      fontSize: 11,
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SliverGap(15),
                SliverToBoxAdapter(
                  child: switch (con.trendingCategoryStatus) {
                    .init || .loading => _trendingCategoryLoader(),
                    .success => ExploreRowCategory(
                      tabController: con.tabController,
                      listCategory: controller.listTrendingCategory,
                      selectedCategory: con.selectedCategoryModel,
                      onSelected: (province) {
                        con.selectCategory(province);
                        con.refreshTrendingPlaces();
                      },
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
                const SliverGap(20),
                if (con.trendingCategoryStatus.isLoading)
                  _trendingPlaceLoader()
                else
                  switch (controller.trendingPlaceStatus) {
                    .success =>
                      controller.listTrendingPlaces.isNotEmpty
                          ? SliverPadding(
                              padding: const .symmetric(horizontal: 10),
                              sliver: SliverList.separated(
                                separatorBuilder: (context, index) =>
                                    const Gap(10),
                                itemCount:
                                    controller.listTrendingPlaces.length >= 5
                                    ? 5
                                    : controller.listTrendingPlaces.length,
                                itemBuilder: (context, index) {
                                  return TrendingPlaceCard(
                                    trendingPlaceModel:
                                        controller.listTrendingPlaces[index],
                                  );
                                },
                              ),
                            )
                          : SliverToBoxAdapter(
                              child: SizedBox(
                                height: 200,
                                child: Center(
                                  child: AppText(text: 'No trending places'),
                                ),
                              ),
                            ),
                    .failed => SliverToBoxAdapter(child: const FailureWidget()),
                    _ => _trendingPlaceLoader(),
                  },
                const SliverGap(10),
              ],
              SliverToBoxAdapter(child: SectionHighlight()),
              const SliverGap(10),
              SliverToBoxAdapter(child: SectionPromotionOffer()),
              const SliverGap(10),
              SliverToBoxAdapter(
                child: SectionPeopleReview(
                  listIndividualReview: con.listPeopleReview,
                  status: con.peopleReviewStatus,
                ),
              ),
              const SliverGap(10),
              SliverToBoxAdapter(child: SectionEvents()),
              const SliverGap(10),
              SliverToBoxAdapter(child: SectionTrendingArea()),
              const SliverGap(10),
              SliverToBoxAdapter(child: SectionSummerVocation()),
              SliverGap(
                MediaQuery.of(context).padding.bottom +
                    kBottomNavigationBarHeight +
                    10,
              ),
            ],
          );
        },
      ),
    );
  }

  SliverPadding _trendingPlaceLoader() => SliverPadding(
    padding: const .symmetric(horizontal: 10),
    sliver: SliverList(
      delegate: SliverChildListDelegate(
        List.generate(
          5,
          (idx) => Padding(
            padding: const .only(bottom: 10),
            child: TrendingPlaceLoading(),
          ),
        ),
      ),
    ),
  );

  Widget _trendingCategoryLoader() => SingleChildScrollView(
    scrollDirection: .horizontal,
    child: Padding(
      padding: const .symmetric(horizontal: 10),
      child: Row(
        spacing: 10,
        children: List.generate(5, (idx) {
          return AppSkeletonLoading(width: 80, height: 30);
        }),
      ),
    ),
  );
}

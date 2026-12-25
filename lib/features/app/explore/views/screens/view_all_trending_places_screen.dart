import 'package:get/get.dart';
import '../../explore.dart';

class ViewAllTrendingPlacesScreen extends GetView<TrendingPlacesController> {
  const ViewAllTrendingPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: const AppBarTitleText(title: 'Trending places'),
        centerTitle: false,
        isBlur: true,
        bottom: PreferredSize(
          preferredSize: const .fromHeight(37),
          child: GetBuilder<TrendingPlacesController>(
            builder: (con) {
              return ExploreRowCategory(
                tabController: con.tabController,
                selectedCategory: con.selectedCategoryModel,
                listCategory: con.listTrendingCategory,
                onSelected: con.selectCategory,
              );
            },
          ),
        ),
      ),
      body: PagingListener<int, TrendingPlaceModel>(
        controller: controller.pagingController,
        builder: (context, state, fetchNextPage) =>
            PagedListView<int, TrendingPlaceModel>.separated(
              separatorBuilder: (context, index) => const Gap(10),
              state: state,
              fetchNextPage: fetchNextPage,
              padding: .only(
                left: 10,
                right: 10,
                top: MediaQuery.of(context).padding.top + 10,
                bottom: MediaQuery.of(context).padding.bottom,
              ),
              builderDelegate: PagedChildBuilderDelegate<TrendingPlaceModel>(
                itemBuilder: (context, trendingPlaceModel, index) =>
                    TrendingPlaceCard(trendingPlaceModel: trendingPlaceModel),
                firstPageProgressIndicatorBuilder: (context) => Column(
                  spacing: 10,
                  children: List.generate(
                    10,
                    (idx) => const TrendingPlaceLoading(),
                  ),
                ),
                newPageProgressIndicatorBuilder: (context) =>
                    const AppLoading(),
                noItemsFoundIndicatorBuilder: (context) =>
                    const Center(child: Text('No trending places yet')),
              ),
            ),
      ),
    );
  }
}

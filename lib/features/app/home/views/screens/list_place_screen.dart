import 'package:get/get.dart';
import '../../home.dart';

class ListPlaceScreen extends GetView<ListPlaceController> {
  const ListPlaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        isBlur: true,
        title: AppBarTitleText(title: LocaleKeys.recommendation),
        centerTitle: false,
      ),
      body: PagingListener(
        controller: controller.pagingController,
        builder: (context, state, fetchNextPage) {
          return PagedListView.separated(
            state: state,
            fetchNextPage: fetchNextPage,
            builderDelegate: PagedChildBuilderDelegate<PlaceModel>(
              itemBuilder: (context, placeModel, index) {
                return Padding(
                  padding: .only(top: index == 0 ? 10 : 0),
                  child: VerticalPlaceCard(
                    placeModel: placeModel,
                    onTap: () => PlaceDetailRoute.go(placeModel),
                    distanceFrom: controller.getDistanceSuffixLabel(placeModel),
                  ),
                );
              },
              firstPageProgressIndicatorBuilder: (_) {
                return Column(
                  children: List.generate(
                    10,
                    (_) => const VerticlePlaceLoadingWidget(),
                  ),
                );
              },
              newPageProgressIndicatorBuilder: (_) =>
                  const Padding(padding: .all(10.0), child: AppLoading()),
              noItemsFoundIndicatorBuilder: (_) {
                return const EmptyVerticalPlace();
              },
            ),
            separatorBuilder: (context, index) => const VerticalPlaceDivider(),
          );
        },
      ),
    );
  }
}

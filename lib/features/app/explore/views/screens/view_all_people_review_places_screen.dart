import 'package:get/get.dart';
import '../../explore.dart';

class ViewAllPeopleReviewPlacesScreen extends GetView<PeopleReviewController> {
  const ViewAllPeopleReviewPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: AppBarTitleText(title: 'People reviews'),
        isBlur: true,
        centerTitle: false,
      ),
      body: PagingListener<int, IndividualReviewModel>(
        controller: controller.pagingController,
        builder: (context, state, fetchNextPage) =>
            PagedListView<int, IndividualReviewModel>.separated(
              padding: .only(
                top: MediaQuery.of(context).padding.top + 10,
                bottom: MediaQuery.of(context).padding.bottom + 10,
                left: 10,
                right: 10,
              ),
              separatorBuilder: (context, index) => const Gap(10),
              state: state,
              fetchNextPage: fetchNextPage,
              builderDelegate: PagedChildBuilderDelegate<IndividualReviewModel>(
                itemBuilder: (context, individualReviewModel, index) =>
                    ReviewCard(
                      showPlaceCard: true,
                      individualReviewModel: individualReviewModel,
                      onToggleHelpful: (isHelpful) => controller.toggleHelpful(
                        checkNull(individualReviewModel.placeModel?.placeID),
                        individualReviewModel,
                        isHelpful: isHelpful,
                      ),
                    ),
                noItemsFoundIndicatorBuilder: (_) =>
                    const Center(child: Text('No reviews yet')),
                firstPageProgressIndicatorBuilder: (_) => const AppLoading(),
                newPageProgressIndicatorBuilder: (_) => const AppLoading(),
              ),
            ),
      ),
    );
  }
}

import 'package:get/get.dart';
import '../../home.dart';

class ListMomentScreen extends GetView<ListMomentController> {
  const ListMomentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        isBlur: true,
        title: Padding(
          padding: const .only(left: 35),
          child: TabRoundedIndicatorWidget(
            showIndicator: false,
            tabController: controller.tabController,
            children: [
              ExtendedTab(label: LocaleKeys.explore),
              ExtendedTab(label: LocaleKeys.following),
              ExtendedTab(label: LocaleKeys.nearBy),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        physics: NeverScrollableScrollPhysics(),
        children: [
          NormalListMoment(
            key: PageStorageKey('list-moment-screen-explore'),
            pagingController: controller.exploreMomentPagingController,
          ),
          NormalListMoment(
            key: PageStorageKey('list-moment-screen-following'),
            pagingController: controller.followingMomentPagingController,
            isFollowing: true,
          ),
          NormalListMoment(
            key: PageStorageKey('list-moment-screen-nearby'),
            pagingController: controller.nearbyMomentPagingController,
            isNearby: true,
          ),
        ],
      ),
    );
  }
}

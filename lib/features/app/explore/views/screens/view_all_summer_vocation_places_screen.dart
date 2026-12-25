import 'package:get/get.dart';
import '../../explore.dart';

class ViewAllSummerVocationPlacesScreen extends StatelessWidget {
  const ViewAllSummerVocationPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: AppBarTitleText(title: 'Summer vacation'),
        isBlur: true,
        centerTitle: false,
      ),
      body: ListView.separated(
        padding: .only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 10,
          bottom: MediaQuery.of(context).padding.bottom + 10,
          left: 10,
          right: 10,
        ),
        separatorBuilder: (context, index) => const Gap(10),
        itemCount: 10,
        itemBuilder: (context, index) {
          return HighlightPlaceCard(
            margin: .zero,
            placeModel: Get.find<HomeController>(
              tag: AuthenticationService.instance.currentSessionTag,
            ).listRecommendPlaces[1],
          );
        },
      ),
    );
  }
}

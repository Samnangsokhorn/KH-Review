import 'package:get/get.dart';
import '../../../explore.dart';

class SectionHighlight extends StatelessWidget {
  const SectionHighlight({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        TitleWidget(
          title: 'Highlight ✨',
          onAllTap: () {
            GoRoutes(
              routeName: RouteName.viewAllHighlightPlacesScreen,
            ).toNamed();
          },
        ),
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Padding(
            padding: const .symmetric(horizontal: 10),
            child: Row(
              spacing: 7,
              children: List.generate(4, (index) {
                return HighlightPlaceCard(
                  placeModel: Get.find<HomeController>(
                    tag: AuthenticationService.instance.currentSessionTag,
                  ).listRecommendPlaces[0],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

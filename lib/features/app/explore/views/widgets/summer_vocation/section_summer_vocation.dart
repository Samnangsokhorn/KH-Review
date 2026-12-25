import 'package:get/get.dart';
import '../../../explore.dart';

class SectionSummerVocation extends StatelessWidget {
  const SectionSummerVocation({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        TitleWidget(
          title: 'Summer vacation ⛱️',
          onAllTap: () {
            GoRoutes(
              routeName: RouteName.viewAllSummerVocationPlacesScreen,
            ).toNamed();
          },
        ),
        const Gap(10),
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Padding(
            padding: const .symmetric(horizontal: 10),
            child: Row(
              spacing: 7,
              children: List.generate(4, (index) {
                return SummerVocationPlaceCard(
                  placeModel: Get.find<HomeController>(
                    tag: AuthenticationService.instance.currentSessionTag,
                  ).listRecommendPlaces[1],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

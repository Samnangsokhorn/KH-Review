import 'package:get/get.dart';
import '../../../explore.dart';

class SectionPromotionOffer extends StatelessWidget {
  const SectionPromotionOffer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [HexColor.fromHex('#DD5846'), HexColor.fromHex('#98487B')],
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          const Gap(10),
          Padding(
            padding: const .symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              crossAxisAlignment: .center,
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      Padding(
                        padding: .only(bottom: 8, top: 8),
                        child: AppText(
                          text: 'Promotion & Offer',
                          color: AppColors.white,
                          fontWeight: .w500,
                          fontSize: 15,
                        ),
                      ),
                      Gap(10),
                      SvgWidget(svg: AssetSVG.promotion),
                      Gap(10),
                    ],
                  ),
                ),
                AllWidget(
                  onTap: () {
                    GoRoutes(
                      routeName: RouteName.viewAllPromotionOfferPlacesScreen,
                    ).toNamed();
                  },
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Padding(
              padding: const .symmetric(horizontal: 10),
              child: Row(
                spacing: 7,
                children: List.generate(4, (index) {
                  return PromotionOfferPlaceCard(
                    placeModel: Get.find<HomeController>(
                      tag: AuthenticationService.instance.currentSessionTag,
                    ).listRecommendPlaces[0],
                  );
                }),
              ),
            ),
          ),
          const Gap(10),
        ],
      ),
    );
  }
}

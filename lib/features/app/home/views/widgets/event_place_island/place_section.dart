import 'package:get/get.dart';
import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/features/app/home/views/widgets/event_place_island/horizontal_list_event.dart';

class PlaceSection extends StatelessWidget {
  const PlaceSection({
    super.key,
    required this.animationController,
    this.index = 0,
  });
  final AnimationController animationController;
  final int index;

  String get currenSessionTag =>
      AuthenticationService.instance.currentSessionTag;

  @override
  Widget build(context) {
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    final boxShadow = BoxShadow(
      blurStyle: .outer,
      color: Theme.brightnessOf(context) == .dark
          ? HexColor.fromHex('#0070FF').withValues(alpha: 0.18)
          : HexColor.fromHex('#F3F6FF'),

      blurRadius: 10,
      offset: const Offset(0, -5),
    );
    return FadeTransition(
      opacity: animationController,
      child: Container(
        width: .infinity,
        height: 235,
        margin: const .only(top: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            boxShadow,
            boxShadow,
            boxShadow,
            boxShadow,
            BoxShadow(
              blurStyle: .outer,
              color: scaffoldColor,
              blurRadius: 0,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: IndexedStack(
          index: index,
          children: [
            const HorizontalListEvent(),
            GetBuilder<HomeController>(
              id: HomeStateID.recommendPlace,
              tag: currenSessionTag,
              builder: (con) {
                return HorizontalListPlace(
                  key: const PageStorageKey(HomeStateID.recommendPlace),
                  listPlace: con.listRecommendPlaces,
                  state: con.recommendPlaceState,
                  showDistance:
                      con.isCurrentProvinceMatchesSelectedProvince &&
                      LocationService.instance.isReady,
                  onViewMore: () {
                    GoRoutes(
                      routeName: RouteName.listPlaceScreen,
                      arguments: {'provonceModel': con.selectedProvince},
                    ).toNamed();
                  },
                );
              },
            ),
            GetBuilder<HomeController>(
              id: HomeStateID.nearbyPlace,
              tag: currenSessionTag,
              builder: (con) {
                return HorizontalListPlace(
                  key: const PageStorageKey(HomeStateID.nearbyPlace),
                  listPlace: con.listNearbyPlace,
                  state: con.nearbyPlaceState,
                  onViewMore: () => Get.find<BaseController>(
                    tag: AuthenticationService.instance.currentSessionTag,
                  ).animateToTab(2),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

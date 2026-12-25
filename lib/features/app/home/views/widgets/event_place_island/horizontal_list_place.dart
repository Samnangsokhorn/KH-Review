import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:scroll_spy/scroll_spy.dart';
import 'package:travel_project/core/network/network_status.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/shared/widgets/card/horizontal_place_card.dart';
import 'package:travel_project/features/place/place_detail_route.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/shared/widgets/empty_widget/empty_horizontal_place.dart';
import 'package:travel_project/shared/widgets/fail_widget/fail_widget.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/shared/widgets/others/horizontal_view_more_wrapper.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/locale/locale_key.dart';

class HorizontalListPlace extends StatefulWidget {
  const HorizontalListPlace({
    super.key,
    required this.listPlace,
    this.state = .loading,
    this.onViewMore,
    this.showDistance = true,
  });

  final List<PlaceModel> listPlace;
  final NetworkStatus state;
  final VoidCallback? onViewMore;
  final bool showDistance;

  @override
  State<HorizontalListPlace> createState() => _HorizontalListPlaceState();
}

class _HorizontalListPlaceState extends State<HorizontalListPlace> {
  List<PlaceModel> get _listPlaces => widget.listPlace;

  NetworkStatus get state => widget.state;

  final spyController = ScrollSpyController<int>();

  @override
  void dispose() {
    spyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (state.isFailed) return const FailureWidget();
    if (state.isSuccess && _listPlaces.isEmpty) {
      return const EmptyHorizontalPlace();
    }
    return HorizontalViewMoreWrapper(
      onViewMore: widget.onViewMore,
      viewMoreWidget: SizedBox(
        width: 110,
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Image.asset(AssetImages.viewMoreHorizontalPlaces),
            const Gap(5),
            const AppText(
              text: LocaleKeys.viewAll,
              fontSize: 12,
              fontWeight: .w500,
              enableResponsive: false,
            ),
          ],
        ),
      ),
      child: ScrollSpyListView<int>.builder(
        controller: spyController,
        region: const ScrollSpyRegion.zone(
          anchor: ScrollSpyAnchor.fraction(0.5),
          extentPx: 10,
        ),
        policy: const ScrollSpyPolicy.closestToAnchor(),
        scrollDirection: .horizontal,
        itemCount: state.isLoading ? 10 : _listPlaces.length,
        physics: state.isLoading
            ? const NeverScrollableScrollPhysics()
            : BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          if (state.isLoading) return _buildLoadingWidget();
          return ScrollSpyItem<int>(
            id: index,
            builder: (context, focusIdx, child) {
              bool isLast = index == _listPlaces.length - 1;
              bool isFirst = index == 0;
              return HorizontalPlaceCard(
                placeModel: _listPlaces[index],
                isFirstCard: isFirst,
                isLastCard: isLast,
                isInViewPort: focusIdx.isPrimary,
                showDistance: widget.showDistance,
                onTap: () async {
                  await PlaceDetailRoute.go(_listPlaces[index]);
                  if (Get.isRegistered<HomeController>(tag: appSessionTag)) {
                    Get.find<HomeController>(tag: appSessionTag).update([
                      HomeStateID.recommendPlace,
                      HomeStateID.nearbyPlace,
                    ]);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLoadingWidget() => const Padding(
    padding: .only(left: 4, top: 4, bottom: 4),
    child: Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .spaceBetween,
      children: [
        AppSkeletonLoading(width: 185, height: 130),
        AppSkeletonLoading(width: 120, height: 15, radius: 4),
        AppSkeletonLoading(width: 85, height: 15, radius: 4),
        AppSkeletonLoading(width: 85, height: 15, radius: 4),
        SizedBox(
          width: 185,
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              AppSkeletonLoading(width: 30, height: 12, radius: 4),
              AppSkeletonLoading(width: 50, height: 12, radius: 4),
            ],
          ),
        ),
        SizedBox(height: 5),
      ],
    ),
  );
}

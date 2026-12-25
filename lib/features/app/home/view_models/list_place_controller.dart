import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:travel_project/core/network/server_response.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/features/app/home/view_models/repository/home_repository.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/features/province/models/province_model.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/services/location_service.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';

class ListPlaceController extends GetxController {
  final _homeRepository = HomeRepository();
  late ProvinceModel provonceModel;

  final int limit = 15;
  bool hasMoreData = true;

  late final PagingController<int, PlaceModel> pagingController =
      PagingController<int, PlaceModel>(
        getNextPageKey: (state) {
          if (!hasMoreData) return null;
          return (state.keys?.last ?? 0) + 1;
        },
        fetchPage: getPlaces,
      );

  final homeController = Get.find<HomeController>(
    tag: AuthenticationService.instance.currentSessionTag,
  );

  String getDistanceSuffixLabel(PlaceModel placeModel) {
    if (LocationService.instance.isReady &&
        homeController.isCurrentProvinceMatchesSelectedProvince) {
      return LocaleKeys.yourLocation.tr;
    }
    return AppTranslationController.find.isENG
        ? checkNull(placeModel.address?.centerPointNameEn)
        : checkNull(placeModel.address?.centerPointNameKh);
  }

  @override
  void onInit() {
    provonceModel = Get.arguments['provonceModel'];
    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
    pagingController.dispose();
  }

  Future<void> refreshPlaces() async {
    hasMoreData = true;
    pagingController.refresh();
  }

  Future<List<PlaceModel>> getPlaces(int page) async {
    var listPlace = <PlaceModel>[];

    final res = await _homeRepository.getPlaces(
      provinceID: provonceModel.provinceId ?? 12,
      type: 'RECOMMEND',
      lat: homeController.isCurrentProvinceMatchesSelectedProvince
          ? LocationService.instance.position?.latitude
          : provonceModel.lat,
      lng: homeController.isCurrentProvinceMatchesSelectedProvince
          ? LocationService.instance.position?.longitude
          : provonceModel.lng,
      page: page,
      limit: limit,
    );

    res.handle(
      onSuccess: (data) {
        final places = data['data']['places'] as List<dynamic>?;

        listPlace =
            places?.map((e) => PlaceModel.fromMap(e)).toList() ??
            <PlaceModel>[];

        final totalPages = data['pagination']?['totalPages'] as int? ?? 1;
        final page = data['pagination']?['page'] as int? ?? 1;

        hasMoreData = page < totalPages;
      },
    );

    return listPlace;
  }
}

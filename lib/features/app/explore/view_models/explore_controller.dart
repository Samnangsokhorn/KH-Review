import 'package:get/get.dart';
import '../explore.dart';

class ExploreController extends GetxController
    with GetTickerProviderStateMixin {
  late ScrollController scrollController;
  Position? get currentPosition => LocationService.instance.position;
  ProvinceModel? provinceMatchesCurrentPosition;
  ProvinceModel? selectedProvince;

  bool get isCurrentProvinceMatchesSelectedProvince =>
      provinceMatchesCurrentPosition?.provinceId ==
      selectedProvince?.provinceId;

  final _exploreRepository = ExploreRepository();
  final _homeRepository = HomeRepository();

  final int _trendingPlaceLimit = 5;
  CategoryModel? selectedCategoryModel;

  late TabController tabController;
  NetworkStatus trendingCategoryStatus = .init;
  List<CategoryModel> listTrendingCategory = [];

  NetworkStatus trendingPlaceStatus = .init;
  List<TrendingPlaceModel> listTrendingPlaces = [];

  NetworkStatus peopleReviewStatus = .init;
  List<IndividualReviewModel> listPeopleReview = [];

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
  }

  @override
  void onReady() {
    super.onReady();
    _init();
  }

  @override
  void onClose() {
    super.onClose();
    scrollController.dispose();
    tabController.dispose();
  }

  Future<void> _init() async {
    try {
      await getProvinceMatchesCurrentLatLng();
    } finally {
      getPeopleReviews();
      await getTrendingCategories();
      if (trendingCategoryStatus.isSuccess) {
        _setDefaultSelectCategory();
        await getTrendingPlaces();
      } else {
        trendingPlaceStatus = .failed;
        update();
      }
    }
  }

  Future<void> getProvinceMatchesCurrentLatLng() async {
    try {
      final res = await _homeRepository.getCurrentProvince(
        lat: currentPosition?.latitude,
        lng: currentPosition?.longitude,
      );
      res.handle(
        onSuccess: (data) {
          final provinceData = data['data'];
          if (provinceData != null) {
            final province = ProvinceModel.fromMap(provinceData);
            provinceMatchesCurrentPosition = province;
            selectedProvince = province;
            update();
          }
        },
      );
    } catch (_) {}
  }

  Future<void> selectProvinceAndRefreshContent(
    ProvinceModel provinceModel,
  ) async {
    selectedProvince = provinceModel;
    selectCategory(null);
    await refreshExplore();
  }

  Future<void> refreshExplore() async {
    if (scrollController.positions.isNotEmpty) scrollController.jumpTo(0.0);
    tabController.dispose();
    refreshPeopleReviews();
    await refreshTrendingCategories();
    if (trendingCategoryStatus.isSuccess) {
      _setDefaultSelectCategory();
      await refreshTrendingPlaces();
    }
  }

  void _setDefaultSelectCategory() {
    if (listTrendingCategory.isEmpty) return;
    selectedCategoryModel = listTrendingCategory.first;
  }

  Future<void> refreshTrendingCategories() async {
    listTrendingCategory.clear();
    await getTrendingCategories();
  }

  Future<void> refreshTrendingPlaces() async {
    listTrendingPlaces.clear();
    await getTrendingPlaces();
  }

  Future<void> refreshPeopleReviews() async {
    listPeopleReview.clear();
    await getPeopleReviews();
  }

  Future<void> getTrendingPlaces() async {
    try {
      if (listTrendingPlaces.isNotEmpty) {
        trendingPlaceStatus = .loadingMore;
      } else {
        trendingPlaceStatus = .loading;
      }
      update();
      final res = await _exploreRepository.getTrendingPlaces(
        limit: _trendingPlaceLimit,
        categoryID: selectedCategoryModel?.categoryID,
        provinceID: selectedProvince?.provinceId,
      );
      res.handle(
        onSuccess: (data) {
          final rawPlaces = data['data']?['places'] as List<dynamic>?;

          if (rawPlaces != null) {
            final places = rawPlaces
                .map((e) => TrendingPlaceModel.fromMap(e))
                .toList();
            listTrendingPlaces.addAll(places);
          }
          trendingPlaceStatus = .success;
          update();
        },
        onFailed: (statusCode, data) {
          trendingPlaceStatus = .failed;
          update();
        },
      );
    } catch (_) {
      trendingPlaceStatus = .failed;
      update();
    }
  }

  Future<void> getPeopleReviews() async {
    try {
      if (listPeopleReview.isNotEmpty) {
        peopleReviewStatus = .loadingMore;
      } else {
        peopleReviewStatus = .loading;
      }
      update();
      final res = await _exploreRepository.getPeopleReviews(
        provinceID: selectedProvince?.provinceId,
      );
      res.handle(
        onSuccess: (data) {
          final rawReviews = data['data']?['reviews'] as List<dynamic>?;

          if (rawReviews != null) {
            final reviews = rawReviews
                .map((e) => IndividualReviewModel.fromMap(e))
                .toList();
            listPeopleReview.addAll(reviews);
          }
          peopleReviewStatus = .success;
          update();
        },
        onFailed: (statusCode, data) {
          peopleReviewStatus = .failed;
          update();
        },
      );
    } catch (_) {
      peopleReviewStatus = .failed;
      update();
    }
  }

  Future<void> getTrendingCategories() async {
    try {
      trendingCategoryStatus = .loading;
      update();
      final res = await _exploreRepository.getTrendingCategories(
        provinceID: selectedProvince?.provinceId,
      );
      res.handle(
        onSuccess: (data) {
          final rawCategories = data['data']?['categories'] as List<dynamic>?;
          if (rawCategories != null) {
            listTrendingCategory = rawCategories
                .map((e) => CategoryModel.fromMap(e))
                .toList();
            tabController = TabController(
              length: listTrendingCategory.length,
              vsync: this,
            );
          }
          trendingCategoryStatus = .success;
          update();
        },
        onFailed: (statusCode, data) {
          trendingCategoryStatus = .failed;
          update();
        },
      );
    } catch (_) {
      trendingCategoryStatus = .failed;
      update();
    }
  }

  void selectCategory(CategoryModel? categoryModel) {
    selectedCategoryModel = categoryModel;
    update();
  }
}

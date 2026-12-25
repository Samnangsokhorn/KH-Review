import 'package:get/get.dart';
import '../explore.dart';

class TrendingPlacesController extends GetxController
    with GetSingleTickerProviderStateMixin {
  static const int _pageSize = 10;

  final _exploreRepository = ExploreRepository();

  late TabController tabController;
  CategoryModel? selectedCategoryModel;
  late List<CategoryModel> listTrendingCategory;

  bool _canFetch = false;
  final bool _blockPagination = true;

  late final PagingController<int, TrendingPlaceModel> pagingController =
      PagingController<int, TrendingPlaceModel>(
        getNextPageKey: (state) {
          if (!_canFetch) return null;
          final lastPage = state.pages?.lastOrNull;
          if (lastPage != null && lastPage.length < _pageSize) return null;
          return state.nextIntPageKey;
        },
        fetchPage: _fetchPage,
      );

  @override
  void onInit() {
    super.onInit();
    selectedCategoryModel =
        Get.arguments?['selectedCategoryModel'] as CategoryModel?;
    listTrendingCategory =
        Get.arguments?['listTrendingCategory'] as List<CategoryModel>? ?? [];
    final selectedIdx = listTrendingCategory.indexWhere(
      (e) => e.categoryID == selectedCategoryModel?.categoryID,
    );
    tabController = TabController(
      length: listTrendingCategory.length,
      vsync: this,
      initialIndex: selectedIdx != -1 ? selectedIdx : 0,
    );
  }

  @override
  void onReady() {
    super.onReady();
    _startFetching();
  }

  @override
  void onClose() {
    pagingController.dispose();
    super.onClose();
  }

  Future<void> refreshPlaces() async {
    pagingController.refresh();
  }

  void _startFetching() {
    _canFetch = true;
    pagingController.refresh(); // triggers the first page request now
  }

  Future<List<TrendingPlaceModel>> _fetchPage(int page) async {
    if (_blockPagination) {
      if (page > 1) return [];
    }
    final res = await _exploreRepository.getTrendingPlaces(
      page: page,
      limit: _pageSize,
      categoryID: selectedCategoryModel?.categoryID,
      provinceID: Get.find<ExploreController>(
        tag: AuthenticationService.instance.currentSessionTag,
      ).selectedProvince?.provinceId,
    );

    List<TrendingPlaceModel> places = [];
    String? errorMessage;

    res.handle(
      onSuccess: (data) {
        final rawCategories = data['data']?['categories'] as List<dynamic>?;
        final rawPlaces = data['data']?['places'] as List<dynamic>?;

        if (rawCategories != null && rawCategories.isNotEmpty) {
          listTrendingCategory = rawCategories
              .map((e) => CategoryModel.fromMap(e))
              .toList();
          update();
        }

        places = (rawPlaces ?? [])
            .map((e) => TrendingPlaceModel.fromMap(e))
            .toList();
      },
      onFailed: (statusCode, data) {
        errorMessage = 'Failed to load trending places ($statusCode)';
      },
    );

    if (errorMessage != null) throw Exception(errorMessage);

    return places;
  }

  void selectCategory(CategoryModel categoryModel) {
    selectedCategoryModel = categoryModel;
    update();
    refreshPlaces();
  }
}

import 'package:get/get.dart';
import 'package:travel_project/features/banner/models/banner_model.dart';
import '../home.dart';

mixin HomeStateID {
  static const homeHeader = 'HOME-HEADER';
  static const category = 'CATEGORY';

  static const recommendPlace = 'RECOMMEND-PLACE';
  static const nearbyPlace = 'NEARBY-PLACE';
  static const area = 'AREA';

  static const exploreMoment = 'EXPLORE-MOMENT';
  static const followingMoment = 'FOLLOWING-MOMENT';
  static const nearbyMoment = 'NEARBY-MOMENT';

  static List<String> all = [
    homeHeader,
    category,
    recommendPlace,
    nearbyPlace,
    area,
    exploreMoment,
    followingMoment,
    nearbyMoment,
  ];
}

class HomeController extends GetxController
    with GetTickerProviderStateMixin, WidgetsBindingObserver {
  final _homeRepository = HomeRepository();

  final iconHomeAndBackToTopController = CarouselSliderController();
  RxBool isBackToTop = false.obs;

  bool enablePlayPauseDependOnVisiblilty = true;

  final nestedKey = GlobalKey<ExtendedNestedScrollViewState>();

  bool isLoadingHome = true;

  //  Province & location
  ProvinceModel? provinceMatchesCurrentPosition;
  ProvinceModel? selectedProvince;
  LocationStatus? previousLocationStatus;
  bool _isShowingLocationDialog = false;
  Position? get currentPosition => LocationService.instance.position;
  bool get isCurrentProvinceMatchesSelectedProvince =>
      provinceMatchesCurrentPosition?.provinceId ==
      selectedProvince?.provinceId;

  //  Category section
  List<CategoryModel> listCategoryModel = [];
  NetworkStatus categoryState = .loading;

  //  Place section
  late AnimationController placeAnimationController;
  late TabController placeSectionTabController;
  RxInt placeTabIndex = 0.obs;
  NetworkStatus recommendPlaceState = .loading;
  List<PlaceModel> listRecommendPlaces = [];
  ProvinceModel? currentLoadedRecommendPlace;
  NetworkStatus nearbyPlaceState = .loading;
  List<PlaceModel> listNearbyPlace = [];
  ProvinceModel? currentLoadedNearbyPlace;
  NetworkStatus areaState = .loading;
  List<AreaModel> listArea = [];

  //  Moment section
  late TabController momentTabController;
  RxInt momentTabIndex = 0.obs;
  final int _momentLimit = 10;
  bool hasMoreExplore = true, hasMoreFollowing = true, hasMoreNearby = true;
  List<BannerModel> listExploreBanner = [];
  ProvinceModel? currentLoadedExploreMoment;
  List<BannerModel> listFollowingBanner = [];
  ProvinceModel? currentLoadedFollowingMoment;
  List<BannerModel> listNearbyBanner = [];
  ProvinceModel? currentLoadedNearbyMoment;

  late final PagingController<int, MomentGridItem>
  exploreMomentPagingController = PagingController<int, MomentGridItem>(
    getNextPageKey: (state) {
      if (!hasMoreExplore) return null;
      return (state.keys?.last ?? 0) + 1;
    },
    fetchPage: getExploreListMoment,
  );

  late final PagingController<int, MomentModel>
  followingMomentPagingController = PagingController<int, MomentModel>(
    getNextPageKey: (state) {
      if (!hasMoreFollowing) return null;
      return (state.keys?.last ?? 0) + 1;
    },
    fetchPage: getFollowingListMoment,
  );

  late final PagingController<int, MomentGridItem>
  nearbyMomentPagingController = PagingController<int, MomentGridItem>(
    getNextPageKey: (state) {
      if (!LocationService.instance.isReady) {
        return null;
      }
      if (!hasMoreNearby) return null;
      return (state.keys?.last ?? 0) + 1;
    },
    fetchPage: getNearbyListMoment,
  );

  List<EventBackgroundModel> listEventsBackground = [];

  bool get isSettingAllowPost {
    if (UserService.instance.myUserModel?.isContentCreator == true) {
      return AppSettingController.instance.allowPostToCreatorUser;
    }
    return AppSettingController.instance.allowPostNormalUser;
  }

  bool get isSettingAllowVideo {
    if (UserService.instance.myUserModel?.isContentCreator == true) {
      return AppSettingController.instance.allowVideoToCreatorUser;
    }
    return AppSettingController.instance.allowVideoToNormalUser;
  }

  bool get isSettingAllowToPostAny => isSettingAllowPost || isSettingAllowVideo;

  final indicatorController = IndicatorController();

  @override
  void onInit() {
    super.onInit();
    placeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    placeAnimationController.forward();
    placeSectionTabController = TabController(length: 3, vsync: this)
      ..addListener(_placeTabListener);
    momentTabController = TabController(length: 3, vsync: this)
      ..addListener(_momentTabListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nestedKey.currentState?.outerController.addListener(() {
        final outerController = nestedKey.currentState?.outerController;
        if (outerController != null) {
          _scrollListener(outerController);
        }
      });
    });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onReady() {
    _init();
    AdDialog(imageUrl: 'assets/image/ad.png', adType: .image).show();
    super.onReady();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == .resumed) _onAppResume();
  }

  @override
  void onClose() {
    placeAnimationController.dispose();
    exploreMomentPagingController.dispose();
    followingMomentPagingController.dispose();
    nearbyMomentPagingController.dispose();
    momentTabController.removeListener(_momentTabListener);
    placeSectionTabController.dispose();
    momentTabController.dispose();
    indicatorController.dispose();
    LocationService.instance.stopTracking();
    LocationService.instance.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  void _placeTabListener() {
    bool isNearbyTab = placeSectionTabController.index == 2;
    if (placeSectionTabController.indexIsChanging) return;
    if (isNearbyTab && !LocationService.instance.isReady) {
      final previousIndex = placeTabIndex.value;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isNearbyTab) {
          placeSectionTabController.index = previousIndex;
          _isShowingLocationDialog = true;

          EnableLocationDialog(
            onOK: () => LocationService.instance.openRelevantSettings(),
          ).show().then((_) {
            _isShowingLocationDialog = false;
          });
        }
      });
    } else {
      onPlaceTabChanged(placeSectionTabController.index);
    }
  }

  void onPlaceTabChanged(int index) {
    if (placeTabIndex.value == index &&
        placeSectionTabController.indexIsChanging) {
      return;
    }

    placeAnimationController.forward(from: 0.0);

    placeTabIndex(index);

    switch (index) {
      case 0:
        if (currentLoadedRecommendPlace?.provinceId !=
            selectedProvince?.provinceId) {
          getRecommendPlaces();
        }
        break;
      case 1:
        if (currentLoadedNearbyPlace?.provinceId !=
            selectedProvince?.provinceId) {
          getNearbyPlaces();
        }
        break;
      case 2:
        if (listArea.isEmpty) getAreas();
        break;
    }
  }

  void _momentTabListener() {
    if (momentTabIndex.value == momentTabController.index ||
        momentTabController.indexIsChanging) {
      return;
    }

    final previousIndex = momentTabIndex.value;

    bool isNearbyTab = momentTabController.index == 2;

    if (isNearbyTab && !LocationService.instance.isReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        momentTabController.index = previousIndex;
        momentTabIndex(previousIndex);
        _isShowingLocationDialog = true;
        EnableLocationDialog(
          onOK: () => LocationService.instance.openRelevantSettings(),
        ).show().then((_) {
          _isShowingLocationDialog = false;
        });
      });
    } else {
      _onMomentTabChanged(momentTabController.index);
    }
  }

  void _onMomentTabChanged(int index) {
    final previousIndex = momentTabIndex.value;
    momentTabIndex(index);
    switch (momentTabIndex.value) {
      case 0:
        if (selectedProvince?.provinceId !=
            currentLoadedExploreMoment?.provinceId) {
          refreshExploreMoment();
        }
        break;
      case 1:
        if (!AuthenticationService.instance.isAuthenticated) {
          GoRoutes(routeName: RouteName.loginRegisterScreen).toNamed();
          momentTabIndex(previousIndex);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            momentTabController.index = previousIndex;
          });
        } else {
          if (selectedProvince?.provinceId !=
              currentLoadedFollowingMoment?.provinceId) {
            refreshFollowingMoment();
          }
        }
        break;
      case 2:
        if (selectedProvince?.provinceId !=
            currentLoadedNearbyMoment?.provinceId) {
          refreshNearByMoment();
        }
        break;
    }
  }

  void _scrollListener(ScrollController scrollController) {
    if (scrollController.offset >= 275 && isBackToTop.value) {
      return;
    }

    final temp = scrollController.offset >= 275;

    if (temp != isBackToTop.value) {
      isBackToTop(temp);
    }
  }

  Future<void> _onAppResume() async {
    if (Get.currentRoute != RouteName.baseScreen) return;
    if (_isShowingLocationDialog) routeBack();
    await LocationService.instance.refresh();
    if (LocationService.instance.status != previousLocationStatus) {
      // if (LocationService.instance.isReady) {
      //   placeSectionTabController.animateTo(1);
      //   momentTabController.animateTo(2);
      // } else {
      //   if (placeTabIndex.value == 1) {
      //     placeSectionTabController.animateTo(0);
      //   }
      //   if (momentTabIndex.value == 2) {
      //     momentTabController.animateTo(0);
      //   }
      // }
      if (!LocationService.instance.isReady) {
        if (placeTabIndex.value == 1) {
          placeSectionTabController.animateTo(0);
        }
        if (momentTabIndex.value == 2) {
          momentTabController.animateTo(0);
        }
      }
      Future.delayed(Duration(milliseconds: 200), () {
        getProvinceMatchesCurrentLatLng();
        refreshHome();
      });
    }
    previousLocationStatus = LocationService.instance.status;
  }

  Future<void> _init() async {
    isLoadingHome = true;
    update(HomeStateID.all);

    await Future.wait([
      _loadAuthenticationAsset(),
      LocationService.instance.startTracking(),
      LocationService.instance.getLocationInformation(),
      AppSettingController.instance.initialize(),
    ]);

    await UserService.instance.getMyInfo();

    previousLocationStatus = LocationService.instance.status;

    try {
      await getProvinceMatchesCurrentLatLng();
    } catch (_) {
    } finally {
      await Future.wait([
        getEventBackgrounds(),
        getCategories(),
        getRecommendPlaces(),
      ]);
      isLoadingHome = false;
      update(HomeStateID.all);
      // if (UserService.instance.showFillDobGender &&
      //     AuthenticationService.instance.isAuthenticated) {
      //   String currenSessionTag =
      //       AuthenticationService.instance.currentSessionTag;
      //   DobGenderDialog(
      //     controller: Get.find<BaseController>(tag: currenSessionTag),
      //   ).show();
      // }
    }
  }

  Future<void> refreshHome() async {
    isLoadingHome = true;
    update(HomeStateID.all);
    await Future.wait([
      UserService.instance.getMyInfo(),
      getEventBackgrounds(),
      refreshCategories(),
      if (placeTabIndex.value == 0) getRecommendPlaces(),
      if (placeTabIndex.value == 1) getNearbyPlaces(),
      if (placeTabIndex.value == 2) getAreas(),
      if (momentTabIndex.value == 0) refreshExploreMoment(),
      if (momentTabIndex.value == 1) refreshFollowingMoment(),
      if (momentTabIndex.value == 2) refreshNearByMoment(),
    ]);
    isLoadingHome = false;
    update(HomeStateID.all);
  }

  Future<void> _loadAuthenticationAsset() async {
    if (AuthenticationService.instance.isAuthenticated) return;
    try {
      final bgPath = Get.isDarkMode
          ? AssetVideos.darkLoginRegisterBg
          : AssetVideos.lightLoginRegisterBg;
      bgPath.endsWith('.mp4')
          ? await AuthBackgroundVideoPreloader.preload(bgPath)
          : AssetLottie(bgPath, backgroundLoading: !kDebugMode).load();
    } catch (_) {}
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
            update([HomeStateID.homeHeader]);
          }
        },
      );
    } catch (_) {}
  }

  void _jumpToTop() {
    final scrollCtl = nestedKey.currentState?.outerController;
    if (scrollCtl != null && scrollCtl.positions.isNotEmpty) {
      scrollCtl.jumpTo(0);
    }
  }

  Future<void> selectProvinceAndRefreshContent(ProvinceModel province) async {
    _jumpToTop();
    selectedProvince = province;
    await refreshHome();
  }

  Future<void> selectCurrentProvinceAndRefreshContent() async {
    if (selectedProvince?.provinceId ==
        provinceMatchesCurrentPosition?.provinceId) {
      return;
    }
    _jumpToTop();
    selectedProvince = provinceMatchesCurrentPosition;
    await refreshHome();
  }

  Future<void> getEventBackgrounds() async {
    try {
      final res = await _homeRepository.getEventsBackground();
      res.handle(
        onSuccess: (data) {
          final listData = data['data'] as List<dynamic>?;
          if (listData != null) {
            listEventsBackground = listData
                .map((e) => EventBackgroundModel.fromMap(e))
                .toList();
          }
        },
      );
    } catch (_) {}
  }

  Future<void> refreshCategories() async {
    listCategoryModel.clear();
    await getCategories();
  }

  Future<void> getCategories() async {
    try {
      categoryState = .loading;
      update([HomeStateID.category]);

      final res = await _homeRepository.getCategories(
        provinceID: selectedProvince?.provinceId ?? 12, // 12 is Phnom Penh
      );

      res.handle(
        onSuccess: (data) {
          final categories = data['data']?['categories'] as List<dynamic>?;
          if (categories != null) {
            listCategoryModel = categories
                .map((e) => CategoryModel.fromMap(e))
                .toList();
          }
          categoryState = .success;
          update([HomeStateID.category]);
        },
        onFailed: (statusCode, data) {
          categoryState = .failed;
          update([HomeStateID.category]);
        },
      );
    } catch (e) {
      categoryState = .failed;
      update([HomeStateID.category]);
    }
  }

  Future<void> getRecommendPlaces() async {
    try {
      recommendPlaceState = .loading;
      update([HomeStateID.recommendPlace]);

      listRecommendPlaces = await getPlaces('RECOMMEND');
      recommendPlaceState = .success;
      update([HomeStateID.recommendPlace]);
    } catch (e) {
      recommendPlaceState = .failed;
      update([HomeStateID.recommendPlace]);
    }
  }

  Future<void> getNearbyPlaces() async {
    try {
      nearbyPlaceState = .loading;
      update([HomeStateID.nearbyPlace]);

      listNearbyPlace = await getPlaces('NEARBY');

      nearbyPlaceState = .success;
      update([HomeStateID.nearbyPlace]);
    } catch (e) {
      nearbyPlaceState = .failed;
      update([HomeStateID.nearbyPlace]);
    }
  }

  Future<void> getAreas() async {
    try {
      areaState = .loading;
      update([HomeStateID.area]);
      final res = await _homeRepository.getAreas(type: 'island_tourism');

      res.handle(
        onSuccess: (data) {
          final areas = data['data'] as List<dynamic>?;
          if (areas != null) {
            listArea = areas.map((e) => AreaModel.fromJson(e)).toList();
          }
          areaState = .success;
          update([HomeStateID.area]);
        },
      );
    } catch (e) {
      areaState = .failed;
      update([HomeStateID.area]);
    }
  }

  Future<List<PlaceModel>> getPlaces(String type) async {
    var listPlace = <PlaceModel>[];

    bool isNearby = type == 'NEARBY';

    final provinceID = isNearby ? null : selectedProvince?.provinceId ?? 12;
    final lat = currentPosition?.latitude ?? selectedProvince?.lat;
    final lng = currentPosition?.longitude ?? selectedProvince?.lng;

    final res = await _homeRepository.getPlaces(
      provinceID: provinceID,
      type: type,
      lat: lat,
      lng: lng,
    );

    res.handle(
      onSuccess: (data) {
        final places = data['data']['places'] as List<dynamic>?;
        final pro = data['data']['currentProvince'] as Map<String, dynamic>?;

        switch (type) {
          case 'NEARBY':
            currentLoadedNearbyPlace = pro != null
                ? ProvinceModel.fromMap(pro)
                : null;
            break;
          case 'RECOMMEND':
            currentLoadedRecommendPlace = pro != null
                ? ProvinceModel.fromMap(pro)
                : null;
            break;
        }

        listPlace =
            places?.map((e) => PlaceModel.fromMap(e)).toList() ??
            <PlaceModel>[];
        for (var place in listPlace) {
          if (place.reviewModel != null) {
            ReviewStoreService.instance.set(
              checkNull(place.placeID),
              place.reviewModel!,
            );
          }
        }
      },
    );

    return listPlace;
  }

  Future<void> refreshExploreMoment() async {
    hasMoreExplore = true;
    exploreMomentPagingController.refresh();
  }

  Future<void> refreshFollowingMoment() async {
    hasMoreFollowing = true;
    followingMomentPagingController.refresh();
  }

  Future<void> refreshNearByMoment() async {
    hasMoreNearby = true;
    nearbyMomentPagingController.refresh();
  }

  Future<List<MomentGridItem>> getExploreListMoment(int page) {
    return getListMoment(
      'EXPLORE',
      page: page,
      limit: _momentLimit,
      includeBanner: true,
    );
  }

  Future<List<MomentModel>> getFollowingListMoment(int page) async {
    final gridItems = await getListMoment(
      'FOLLOWING',
      page: page,
      limit: _momentLimit,
      includeBanner: false,
    );

    return gridItems
        .whereType<MomentModelGridItem>()
        .map((item) => item.moment)
        .toList();
  }

  Future<List<MomentGridItem>> getNearbyListMoment(int page) {
    return getListMoment(
      'NEARBY',
      page: page,
      limit: _momentLimit,
      isNearby: true,
      includeBanner: true,
    );
  }

  Future<List<MomentGridItem>> getListMoment(
    String type, {
    bool isNearby = false,
    bool includeBanner = false,
    int page = 1,
    int limit = 10,
  }) async {
    final items = <MomentGridItem>[];

    int? provinceID;
    double? lat;
    double? lng;

    if (isNearby) {
      provinceID = null;
      lat = currentPosition?.latitude;
      lng = currentPosition?.longitude;
    } else {
      provinceID = selectedProvince?.provinceId ?? 12;
    }

    final res = await _homeRepository.getMoments(
      provinceID: provinceID,
      type: type,
      lat: lat,
      lng: lng,
      page: page,
      limit: limit,
    );

    res.handle(
      onSuccess: (data) {
        final province =
            data['data']['currentProvince'] as Map<String, dynamic>?;
        final banners = data['data']['banners'] as List<dynamic>?;
        final moments = data['data']['moments'] as List<dynamic>?;
        final pagination = data['data']['pagination'] as Map<String, dynamic>?;

        final parsedBanners =
            banners?.map((e) => BannerModel.fromJson(e)).toList() ??
            <BannerModel>[];

        final parsedMoments =
            moments?.map((e) => MomentModel.fromMap(e)).toList() ??
            <MomentModel>[];

        _setMomentDataByType(
          type,
          currentProvince: province,
          listBanner: parsedBanners,
          pagination: pagination,
        );

        if (page == 1 && includeBanner && parsedBanners.isNotEmpty) {
          items.add(MomentBannerGridItem(parsedBanners));
        }

        items.addAll(
          parsedMoments.map((moment) => MomentModelGridItem(moment)),
        );
      },
    );

    return items;
  }

  void _setMomentDataByType(
    String type, {
    Map<String, dynamic>? currentProvince,
    List<BannerModel>? listBanner,
    Map<String, dynamic>? pagination,
  }) {
    switch (type) {
      case 'EXPLORE':
        if (currentProvince != null) {
          currentLoadedExploreMoment = ProvinceModel.fromMap(currentProvince);
        }

        if (listBanner != null) {
          listExploreBanner = listBanner;
        }

        hasMoreExplore = pagination?['hasMore'] ?? false;
        update([HomeStateID.exploreMoment]);
        break;

      case 'FOLLOWING':
        if (currentProvince != null) {
          currentLoadedFollowingMoment = ProvinceModel.fromMap(currentProvince);
        }

        if (listBanner != null) {
          listFollowingBanner = listBanner;
        }

        hasMoreFollowing = pagination?['hasMore'] ?? false;
        update([HomeStateID.followingMoment]);
        break;

      case 'NEARBY':
        if (currentProvince != null) {
          currentLoadedNearbyMoment = ProvinceModel.fromMap(currentProvince);
        }

        if (listBanner != null) {
          listNearbyBanner = listBanner;
        }

        hasMoreNearby = pagination?['hasMore'] ?? false;
        update([HomeStateID.nearbyMoment]);
        break;
    }
  }

  void setEnablePlayPauseDependOnVisiblilty(bool value) {
    enablePlayPauseDependOnVisiblilty = value;
    update();
  }

  void backToTop() {
    nestedKey.currentState?.outerController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeIn,
    );
  }
}

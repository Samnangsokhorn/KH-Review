import 'package:get/get.dart';
import 'package:travel_project/features/banner/models/banner_model.dart';
import '../home.dart';

class ListMomentController extends GetxController
    with GetSingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _homeRepository = HomeRepository();
  final int _limit = 10;
  bool hasMore = true;

  final homeController = Get.find<HomeController>(
    tag: AuthenticationService.instance.currentSessionTag,
  );

  ProvinceModel? get selectedProvince => homeController.selectedProvince;

  Position? get currentPosition => LocationService.instance.position;

  late String type;
  MomentModel? targetMomentModel;

  bool hasMoreExplore = true;
  bool hasMoreFollowing = true;
  bool hasMoreNearby = true;

  List<BannerModel> listExploreBanner = [];
  ProvinceModel? currentLoadedExploreMoment;

  List<BannerModel> listFollowingBanner = [];
  ProvinceModel? currentLoadedFollowingMoment;

  List<BannerModel> listNearbyBanner = [];
  ProvinceModel? currentLoadedNearbyMoment;

  late final PagingController<int, MomentModel> exploreMomentPagingController =
      PagingController<int, MomentModel>(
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

  late final PagingController<int, MomentModel> nearbyMomentPagingController =
      PagingController<int, MomentModel>(
        getNextPageKey: (state) {
          if (!hasMoreNearby) return null;
          return (state.keys?.last ?? 0) + 1;
        },
        fetchPage: getNearbyListMoment,
      );

  RxInt currentIndex = 0.obs;
  late TabController tabController;

  LocationStatus? previousLocationStatus;

  @override
  void onInit() {
    super.onInit();
    type = Get.arguments?['type'] ?? '';
    targetMomentModel = Get.arguments?['targetMomentModel'] as MomentModel?;
    if (type == 'EXPLORE') {
      currentIndex.value = 0;
    } else if (type == 'FOLLOWING') {
      currentIndex.value = 1;
    } else if (type == 'NEARBY') {
      currentIndex.value = 2;
    } else {
      currentIndex.value = 0;
    }
    tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: currentIndex.value,
    )..addListener(_tabListener);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    exploreMomentPagingController.dispose();
    followingMomentPagingController.dispose();
    nearbyMomentPagingController.dispose();
    tabController.removeListener(_tabListener);
    tabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == .resumed) _onAppResume();
  }

  Future<void> _onAppResume() async {
    if (Get.currentRoute != RouteName.listMomentScreen) return;
    bool isDialogOpen = Get.isDialogOpen ?? false;
    if (isDialogOpen) routeBack();
    await LocationService.instance.refresh();
    if (LocationService.instance.status != previousLocationStatus) {
      if (LocationService.instance.isReady) {
        if (isDialogOpen) tabController.animateTo(2);
      } else {
        if (currentIndex.value == 2) {
          tabController.animateTo(0);
        }
      }
      Future.delayed(Duration(milliseconds: 200), () {
        refreshNearByMoment();
      });
    }
    previousLocationStatus = LocationService.instance.status;
  }

  void _tabListener() {
    if (currentIndex.value == tabController.index ||
        tabController.indexIsChanging) {
      return;
    }

    bool isNearbyTab = tabController.index == 2;
    if (tabController.indexIsChanging) return;
    if (isNearbyTab && !LocationService.instance.isReady) {
      final previousIndex = currentIndex.value;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isNearbyTab) {
          tabController.index = previousIndex;
          EnableLocationDialog(
            onOK: () => LocationService.instance.openRelevantSettings(),
          ).show();
        }
      });
    } else {
      onTabChanged(tabController.index);
    }
  }

  void onTabChanged(int index) {
    currentIndex.value = index;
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

  Future<List<MomentModel>> getExploreListMoment(int page) {
    return getListMoment(
      'EXPLORE',
      page: page,
      limit: _limit,
      includeBanner: false,
    );
  }

  Future<List<MomentModel>> getFollowingListMoment(int page) async {
    final gridItems = await getListMoment(
      'FOLLOWING',
      page: page,
      limit: _limit,
      includeBanner: false,
    );

    return gridItems.whereType<MomentModel>().map((item) => item).toList();
  }

  Future<List<MomentModel>> getNearbyListMoment(int page) {
    return getListMoment(
      'NEARBY',
      page: page,
      limit: _limit,
      isNearby: true,
      includeBanner: false,
    );
  }

  Future<List<MomentModel>> getListMoment(
    String type, {
    bool isNearby = false,
    bool includeBanner = false,
    int page = 1,
    int limit = 10,
  }) async {
    final items = <MomentModel>[];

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
      targetMomentID: this.type == type ? targetMomentModel?.momentID : null,
    );

    res.handle(
      onSuccess: (data) {
        final province =
            data['data']['currentProvince'] as Map<String, dynamic>?;
        final moments = data['data']['moments'] as List<dynamic>?;
        final pagination = data['data']['pagination'] as Map<String, dynamic>?;

        final parsedMoments =
            moments?.map((e) => MomentModel.fromMap(e)).toList() ??
            <MomentModel>[];

        _setMomentDataByType(
          type,
          currentProvince: province,
          pagination: pagination,
        );

        items.addAll(parsedMoments.map((moment) => moment));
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
}

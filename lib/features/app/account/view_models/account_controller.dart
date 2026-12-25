import 'package:get/get.dart';
import '../account.dart';

enum EnumProfileTab {
  post,
  review,
  repost,
  savePlace,
  saveMoment,
  like,
  checkin,
}

class AccountController extends GetxController
    with GetTickerProviderStateMixin {
  final authRepository = AuthRepository();
  final formKey = GlobalKey<FormState>();
  final usernameKey = GlobalKey<FormFieldState<String>>();
  // late UsernameSuggestionController usernameSuggestionController;
  // final usernameController = TextEditingController().obs;
  // final passwordController = TextEditingController();
  // final cPasswordController = TextEditingController();
  final isPassSecured = true.obs;
  final isCPassSecured = true.obs;

  late List<String> listTab;

  RxInt currentIdx = 0.obs;
  late TabController tabController;

  UserModel? get userModel => UserService.instance.myUserModel;

  bool get isContentCreator => userModel?.isContentCreator ?? false;

  final storageService = Get.find<StorageService>();
  final accountRepository = AccountRepository();

  late TabController saveTabController;
  RxInt currentSaveIdx = 0.obs;

  RxInt totalSavePlaceCount = 0.obs;
  RxInt totalSaveMomentCount = 0.obs;

  set setTotalSavePlaceCount(int count) {
    totalSavePlaceCount(count);
  }

  set setTotalSaveMomentCount(int count) {
    totalSaveMomentCount(count);
  }

  bool get isLinkedWithGoogle =>
      UserService.instance.myUserModel?.isLinkedWithGoogle ?? true;

  bool get isLinkedWithApple =>
      UserService.instance.myUserModel?.isLinkedWithApple ?? true;

  bool get hasPassword => UserService.instance.myUserModel?.hasPassword ?? true;

  final StreamController<double> _progressController =
      StreamController<double>.broadcast();

  Stream<double> get progressStream => _progressController.stream;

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

  bool _showToolTip = true;

  bool get showToolTip => _showToolTip;

  set showToolTip(bool value) {
    _showToolTip = value;
    update();
  }

  bool isLoadingUserInfo = true;

  @override
  void onInit() {
    listTab = [
      AssetSVG.staggeredGrid,
      AssetSVG.feedback,
      AssetSVG.repost,
      AssetSVG.save,
      AssetSVG.heart,
      // AssetSVG.checkIn,
    ];
    // usernameController.value.text =
    //     UserService.instance.myUserModel?.userName ?? '';
    // usernameSuggestionController = Get.put(
    //   tag: TagUtil.create('account-bottom-sheet'),
    //   UsernameSuggestionController(
    //     usernameController: usernameController.value,
    //   ),
    // );

    _initTab();

    tabController =
        TabController(
          length: listTab.length,
          vsync: this,
          initialIndex: currentIdx.value,
        )..addListener(() {
          currentIdx(tabController.index);
        });
    saveTabController =
        TabController(
          length: 2,
          vsync: this,
          initialIndex: currentSaveIdx.value,
        )..addListener(() {
          currentSaveIdx(saveTabController.index);
        });
    super.onInit();
  }

  @override
  void onClose() {
    // usernameController.value.dispose();
    // passwordController.dispose();
    // cPasswordController.dispose();
    tabController.dispose();
    saveTabController.dispose();
    _progressController.close();
    super.onClose();
  }

  @override
  void onReady() {
    super.onReady();
    getMyInfo().then((_) {
      // if ((!isLinkedWithGoogle && !isLinkedWithApple) && !hasPassword) {
      //   UsernamePasswordBottomSheet(controller: this).show();
      // }
    });
  }

  void _initTab() {
    final tab = Get.arguments?['tab'] as EnumProfileTab?;
    if (tab != null) {
      if (tab == .repost) {
        currentIdx.value = 2;
      } else if (tab == .savePlace || tab == .saveMoment) {
        currentIdx.value = 3;
        if (tab == .saveMoment) {
          currentSaveIdx.value = 1;
        } else {
          currentSaveIdx.value = 0;
        }
      } else if (tab == .like) {
        currentIdx.value = 4;
      }
    }
  }

  Future<void> getMyInfo() async {
    isLoadingUserInfo = true;
    update();
    await UserService.instance.getMyInfo();
    isLoadingUserInfo = false;
    update();
  }

  Future<void> refreshUserProfile(String tag) async {
    getMyInfo();
    switch (currentIdx.value) {
      case 0:
        Get.find<UserMomentController>(tag: '$tag-post').refreshMoment();
        break;
      case 1:
        Get.find<UserReviewController>(tag: tag).refreshReview();
        break;
      case 2:
        Get.find<UserMomentController>(tag: '$tag-repost').refreshMoment();
        break;
      case 3:
        if (currentSaveIdx.value == 0) {
          Get.find<UserPlaceController>(tag: tag).refreshPlaces();
        } else {
          Get.find<UserMomentController>(tag: '$tag-save').refreshMoment();
        }
        break;
      case 4:
        Get.find<UserMomentController>(tag: '$tag-like').refreshMoment();
        break;
    }
  }

  void changePassVisibleStatus() => isPassSecured(!isPassSecured.value);

  void changeCPassVisibleStatus() => isCPassSecured(!isCPassSecured.value);

  // void setUsernamePassword() async {
  //   try {
  //     DialogLoader.show();
  //     final res = await authRepository.setUsernamePassword(
  //       usernameController.value.text.trim(),
  //       passwordController.text.trim(),
  //     );

  //     ServerResponse(
  //       res,
  //       onSuccess: (data) async {
  //         final accessToken = data['accessToken'] ?? '';
  //         storageService.setInLocalAccessToken(accessToken);
  //         final userModel = UserModel.fromMap(data['user']);
  //         UserService.instance.setMyUserModel = userModel;
  //         routeBack();
  //         Future.delayed(Duration(seconds: 1), () {
  //           update();
  //           AppToast.show('Username and Password has been set.');
  //         });
  //       },
  //     ).handle();
  //   } finally {
  //     DialogLoader.hide();
  //   }
  // }

  Future<void> uploadProfile(File file) async {
    try {
      DialogLoader.showProgress(progressStream);

      final res = await accountRepository.uploadProfile(
        userID: checkNull(UserService.instance.myUserModel?.sId),
        file: file,
        onProgress: (p) {
          _progressController.add(p);
        },
      );
      res.handle(
        onSuccess: (data) {
          final userModel = UserModel.fromMap(data['data']);
          UserService.instance.setMyUserModel = userModel;
          Future.delayed(Duration(seconds: 1), () {
            update();
          });
        },
      );
    } finally {
      DialogLoader.hide();
    }
  }
}

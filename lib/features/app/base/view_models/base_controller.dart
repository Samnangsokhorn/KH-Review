import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:travel_project/features/app/base/views/widgets/dialog/claim_request_approval_dialog.dart';
import 'package:travel_project/services/notification_service.dart';
import '../base.dart';

class BaseController extends GetxController with GetTickerProviderStateMixin {
  final _authRepository = AuthRepository();

  final formKey = GlobalKey<FormState>();
  final dobController = TextEditingController().obs;
  final genderController = TextEditingController().obs;

  final initialdate = DateTime(2000, 11, 23).obs;
  String genderValue = EnumGender.male.value;

  bool get isAuthenticated => AuthenticationService.instance.isAuthenticated;

  int currentIndex = 0;
  late TabController tabController;
  late List<AnimationController> listAnimationController;

  List<({String icon, String label})> listBaseMenu = [
    (icon: AssetLotties.home, label: LocaleKeys.home),
    (icon: AssetLotties.trending, label: LocaleKeys.explore),
    (icon: AssetLotties.location, label: LocaleKeys.location),
    (icon: AssetLotties.chat, label: LocaleKeys.chat),
    (icon: AssetLotties.account, label: LocaleKeys.account),
  ];

  RxBool showNavigationBar = true.obs;

  bool showClaimRequestForegroundNotification = true;

  @override
  void onInit() {
    tabController = TabController(
      length: listBaseMenu.length,
      vsync: this,
      animationDuration: Duration(milliseconds: 350),
    );
    listAnimationController = List.generate(listBaseMenu.length, (index) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
      );
    });
    listAnimationController[currentIndex].forward();
    super.onInit();
  }

  @override
  void onReady() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        'onMessage : ${message.notification}, showClaimRequestForegroundNotification : $showClaimRequestForegroundNotification',
      );
      if (showClaimRequestForegroundNotification) {
        NotificationService.instance.showAppNotification(message);
      } else {
        ClaimRequestApprovalDialog.show();
      }
    });

    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message == null) return;
      NotificationService.instance.onNotificationHandleClick(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      NotificationService.instance.onNotificationHandleClick(message);
    });

    if (AppSettingController.instance.isSettingNull) {
      Future.delayed(Duration(seconds: 2), () {
        AppSettingController.instance.initialize();
      });
    }
    super.onReady();
  }

  @override
  void onClose() {
    dobController.value.dispose();
    genderController.value.dispose();
    tabController.dispose();
    for (var c in listAnimationController) {
      c.dispose();
    }
    super.onClose();
  }

  void resetTab() {
    animateToTab(0);
  }

  void animateToTab(int index) {
    if (!isAuthenticated) {
      GoRoutes(routeName: RouteName.loginRegisterScreen).toNamed();
      return;
    }
    bool didSelected = currentIndex == index;

    if (!didSelected) {
      listAnimationController[currentIndex].reset();
    }

    final homeController = Get.find<HomeController>(tag: appSessionTag);
    if (didSelected && index == 0 && homeController.isBackToTop.value) {
      homeController.backToTop();
    }

    switchIndex(index);

    double from = 0.25;
    switch (index) {
      case 4:
        from = 0.065;
        break;
      default:
        from = 0.25;
        break;
    }
    // if (!didSelected) {
    listAnimationController[index].forward(from: from);
    // }
  }

  void switchIndex(int currentIndex) {
    this.currentIndex = currentIndex;
    update();
  }

  void setDobGender() async {
    try {
      DialogLoader.show();
      var res = await _authRepository.setDobGender(
        DateUtil.formatYMD(initialdate.value),
        genderValue,
      );
      res.handle(
        onSuccess: (data) async {
          final accessToken = data['accessToken'] ?? '';
          final refreshToken = data['refreshToken'] ?? '';
          final userModel = UserModel.fromMap(data['user']);
          UserService.instance.setMyUserModel = userModel;
          await AuthenticationService.instance.storeLocalData(
            accessToken: accessToken,
            refreshToken: refreshToken,
            userID: userModel.sId,
          );
          routeBack();
          Future.delayed(Duration(milliseconds: 600), () {
            AppToast.show('Dob and Gender have been set.');
          });
        },
      );
    } finally {
      DialogLoader.hide();
    }
  }

  void setNavBarStatus(bool status) {
    if (status != showNavigationBar.value) {
      showNavigationBar.value = status;
    }
  }
}

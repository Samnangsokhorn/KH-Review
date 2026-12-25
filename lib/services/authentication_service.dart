import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/base/view_models/base_controller.dart';
import 'package:travel_project/features/auth/view_models/repository/firebase_auth_repository.dart';
import 'package:travel_project/services/individual_review_store_service.dart';
import 'package:travel_project/services/review_store_service.dart';
import 'package:travel_project/services/storage_service.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/constant/pref_keys.dart';
import '../core/routes/route_name.dart';

String get appSessionTag => AuthenticationService.instance.currentSessionTag;

class AuthenticationService extends GetxService {
  static AuthenticationService get instance =>
      Get.find<AuthenticationService>();

  late String accessToken;
  late String refreshToken;
  String? userID;

  bool get isAuthenticated => accessToken.isNotEmpty;

  int _session = 1;

  String get currentSessionTag => '[#session-$_session]';

  final _storageService = Get.find<StorageService>();

  final _storage = FlutterSecureStorage();

  Future<AuthenticationService> initialize() async {
    await getLocalData();
    return this;
  }

  Future<void> getLocalData() async {
    accessToken = await _storage.read(key: PrefKeys.accessToken) ?? '';
    refreshToken = await _storage.read(key: PrefKeys.refreshToken) ?? '';
    userID = await _storage.read(key: PrefKeys.userID);
  }

  Future<void> storeLocalData({
    required String accessToken,
    required String refreshToken,
    String? userID,
  }) async {
    await _storage.write(key: PrefKeys.accessToken, value: accessToken);
    await _storage.write(key: PrefKeys.refreshToken, value: refreshToken);
    if (userID != null) {
      await _storage.write(key: PrefKeys.userID, value: userID);
    }
    await getLocalData();
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    await _storageService.clearAllStorage();
    IndividualReviewStoreService.instance.clear();
    ReviewStoreService.instance.clear();
    if (UserService.instance.myUserModel?.google != null) {
      await FirebaseAuthRepository.signOutGoogle();
    }
    if (UserService.instance.myUserModel?.apple != null) {
      await FirebaseAuthRepository.signOutApple();
    }
    UserService.instance.clear();
    clearLocalData();
    refreshAppSession();
  }

  void refreshAppSession() {
    _session += 1;
    Get.offAllNamed<void>(RouteName.baseScreen);
    if (Get.isRegistered<BaseController>(tag: currentSessionTag)) {
      Get.find<BaseController>(tag: currentSessionTag).update();
    } else {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (Get.isRegistered<BaseController>(tag: currentSessionTag)) {
          Get.find<BaseController>(tag: currentSessionTag).update();
        }
      });
    }
  }

  void clearLocalData() {
    accessToken = '';
    refreshToken = '';
    userID = null;
  }
}

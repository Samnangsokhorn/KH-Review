import 'package:get/get.dart';
import '../account.dart';

class AddChangePasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final cPasswordController = TextEditingController();

  late bool isAdd;

  final accountRepo = AccountRepository();

  UserModel? get userModel => UserService.instance.myUserModel;

  bool get hasEmail => userModel?.hasEmail ?? false;

  bool get hasPhone => userModel?.hasPhone ?? false;

  RxBool isPasswordSecure = true.obs;
  RxBool isNewPasswordSecure = true.obs;
  RxBool isNewCPasswordSecure = true.obs;

  set setPasswordSecure(bool isPasswordSecure) {
    this.isPasswordSecure(isPasswordSecure);
  }

  set setNewPasswordSecure(bool isNewPasswordSecure) {
    this.isNewPasswordSecure(isNewPasswordSecure);
  }

  set setNewCPasswordSecure(bool isNewCPasswordSecure) {
    this.isNewCPasswordSecure(isNewCPasswordSecure);
  }

  @override
  void onInit() {
    final arg = Get.arguments ?? {};
    isAdd = arg['isAdd'] ?? false;
    super.onInit();
  }

  @override
  void onClose() {
    passwordController.dispose();
    newPasswordController.dispose();
    cPasswordController.dispose();
    super.onClose();
  }

  Future<void> addOrChangePassword() async {
    try {
      DialogLoader.show();
      final res = isAdd
          ? await accountRepo.addPassword(passwordController.text)
          : await accountRepo.changePassword(
              passwordController.text,
              newPasswordController.text,
            );

      res.handle(
        onSuccess: (data) {
          routeBack();
          Future.delayed(Duration(seconds: 1), () {
            if (isAdd) {
              AppToast.show('Password has been set.');
              if (UserService.instance.myUserModel != null) {
                UserService.instance.setMyUserModel = UserService
                    .instance
                    .myUserModel!
                    .copyWith(hasPassword: true);
              }
            } else {
              AppToast.show('Password has been changed.');
            }
          });
        },
      );
    } finally {
      DialogLoader.hide();
    }
  }
}

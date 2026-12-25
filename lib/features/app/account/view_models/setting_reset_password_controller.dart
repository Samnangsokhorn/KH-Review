import 'package:get/get.dart';
import '../account.dart';

class SettingResetPasswordController extends GetxController {
  final authRepository = AccountRepository();
  final key = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final cPasswordController = TextEditingController();

  RxBool isSecurePassword = true.obs;
  RxBool isSecureCPassword = true.obs;

  @override
  void onClose() {
    passwordController.dispose();
    cPasswordController.dispose();
    super.onClose();
  }

  void changePassVisibleStatus() => isSecurePassword(!isSecurePassword.value);

  void changeCPassVisibleStatus() =>
      isSecureCPassword(!isSecureCPassword.value);

  void resetPassword() async {
    try {
      DialogLoader.show();
      final res = await authRepository.resetPasswordAfterVerifyingOTP(
        passwordController.text,
      );
      res.handle(
        onSuccess: (data) {
          Get.until((r) => Get.currentRoute == RouteName.settingScreen);
          Future.delayed(Duration(seconds: 1), () {
            AppToast.show('Password has been reset.');
          });
        },
      );
    } finally {
      DialogLoader.hide();
    }
  }
}

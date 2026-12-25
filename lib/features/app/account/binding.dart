import 'package:get/get.dart';
import 'package:travel_project/features/app/account/view_models/add_change_password_controller.dart';
import 'package:travel_project/features/app/account/view_models/confirm_otp_controller.dart';
import 'package:travel_project/features/app/account/view_models/add_change_email_phone_controller.dart';
import 'package:travel_project/features/app/account/view_models/confirm_phone_email_controller.dart';
import 'package:travel_project/features/app/account/view_models/setting_controller.dart';
import 'package:travel_project/features/app/account/view_models/setting_reset_password_controller.dart';
import 'package:travel_project/features/app/account/view_models/user_info_controller.dart';

class UserInfoBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(UserInfoController());
  }
}

class ConfirmOtpBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(ConfirmOtpController());
  }
}

class AddChangeEmailPhoneBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(AddChangeEmailPhoneController());
  }
}

class AddChangePasswordBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(AddChangePasswordController());
  }
}

class SettingBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(SettingController());
  }
}

class ConfirmPhoneOrEmailBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(ConfirmPhoneOrEmailController());
  }
}

class SettingResetPasswordBinding implements Bindings {
  @override
  void dependencies() {
    Get.put(SettingResetPasswordController());
  }
}

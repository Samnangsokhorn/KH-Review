import 'package:get/get.dart';

class ConfirmPhoneOrEmailController extends GetxController {
  late bool isPhone;
  late String phoneOrEmail;

  @override
  void onInit() {
    final arg = Get.arguments ?? {};
    isPhone = arg['isPhone'] as bool;
    phoneOrEmail = arg['phoneOrEmail'] as String;
    super.onInit();
  }
}

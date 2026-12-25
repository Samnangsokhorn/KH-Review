import 'package:get/get.dart';
import '../account.dart';

class AddChangeEmailPhoneController extends GetxController {
  late bool isPhone;
  late bool isAdd;
  final formKey = GlobalKey<FormState>();
  final textCtl = TextEditingController();
  final accountRepo = AccountRepository();

  @override
  void onInit() {
    super.onInit();
    isPhone = Get.arguments['isPhone'] as bool;
    isAdd = Get.arguments['isAdd'] as bool;
  }

  @override
  void dispose() {
    textCtl.dispose();
    super.dispose();
  }

  Future<void> requestOTP() async {
    try {
      final email = textCtl.text;
      final phone = formatPhoneNumber(textCtl.text);
      final myEmail = checkNull(UserService.instance.myUserModel?.email);
      final myPhone = checkNull(UserService.instance.myUserModel?.phone);

      if (isPhone) {
        if (phone == myPhone) {
          AppToast.show(
            'This phone number is already being used in your account.',
          );
          return;
        }
      } else {
        if (email == myEmail) {
          AppToast.show('This email is already being used in your account.');
          return;
        }
      }

      DialogLoader.show();

      final res = isPhone
          ? await accountRepo.requestPhoneOTP2AddOrChangePhone(phone)
          : await accountRepo.requestEmailOTP2AddOrChangeEmail(email);

      res.handle(
        onSuccess: (data) {
          final tokenOTP = data['tokenOTP'] as String?;
          if (tokenOTP != null) {
            GoRoutes(
              routeName: RouteName.confirmOtpScreen,
              arguments: {
                'isPhone': isPhone,
                'tokenOTP': tokenOTP,
                'phoneOrEmail': textCtl.text,
                'isResetPassword': false,
              },
            ).toNamed();
          }
        },
        onFailed: _onRequestOTPFailed,
      );
    } finally {
      DialogLoader.hide();
    }
  }

  void _onRequestOTPFailed(int statusCode, Map<String, dynamic> data) {
    switch (statusCode) {
      case 429:
        Future.delayed(
          Duration(milliseconds: 500),
          () => OtpExceedDialog().show(),
        );
        break;
      default:
        FailedRequestToast.show(data);
        break;
    }
  }
}

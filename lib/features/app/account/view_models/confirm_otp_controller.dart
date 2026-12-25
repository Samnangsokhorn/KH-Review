import 'package:get/get.dart';
import '../account.dart';

class ConfirmOtpController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late bool isPhone;
  late bool isResetPassword;
  String tokenOTP = '';
  late String phoneOrEmail;

  final accountRepository = AccountRepository();

  // For OTP Animation Only
  late AnimationController animationController;
  RxBool isVerifying = false.obs;
  RxBool isSuccess = false.obs;
  RxBool showReponsedIcon = false.obs;
  Timer? timer;
  final focusNode = FocusNode();
  final expiredInTime = otpExpireDuration.obs;

  final key = GlobalKey<FormState>();
  RxBool tooManyAttemptsToVerifyOTP = false.obs;
  RxBool wrongVerify = false.obs;
  RxBool otpExpired = false.obs;
  DateTime? lastRequestAt;

  @override
  void onInit() {
    final arg = Get.arguments ?? {};
    isPhone = arg['isPhone'];
    isResetPassword = arg['isResetPassword'] ?? false;
    tokenOTP = arg['tokenOTP'] ?? '';
    phoneOrEmail = arg['phoneOrEmail'] ?? '';
    animationController = AnimationController(vsync: this);
    super.onInit();
  }

  @override
  void onReady() {
    if (isResetPassword) requestOTP2ResetPassword();
    startTimer();
    lastRequestAt = DateTime.now();
    super.onReady();
  }

  @override
  void onClose() {
    timer?.cancel();
    animationController.dispose();
    focusNode.dispose();
    super.onClose();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (expiredInTime.value.inSeconds > 0) {
        expiredInTime.value = Duration(
          seconds: expiredInTime.value.inSeconds - 1,
        );
      } else {
        t.cancel();
      }
    });
  }

  Future<void> resendOTP() async {
    if (isResetPassword) {
      await resendOTP2ResetPassword();
    } else {
      await resendOTP2AddOrChangePhoneOrEmail();
    }
  }

  Future<void> verifyOTP(String otpCode) async {
    wrongVerify(false);
    tooManyAttemptsToVerifyOTP(false);
    if (isResetPassword) {
      await verifyOTP2ResetPassword(otpCode);
    } else {
      await verifyOTP2AddOrChangePhoneOrEmail(otpCode);
    }
  }

  Future<void> resendOTP2AddOrChangePhoneOrEmail() async {
    try {
      otpExpired(false);
      wrongVerify(false);
      tooManyAttemptsToVerifyOTP(false);
      key.currentState?.validate();

      DialogLoader.show();
      final res = isPhone
          ? await accountRepository.requestPhoneOTP2AddOrChangePhone(
              phoneOrEmail,
            )
          : await accountRepository.requestEmailOTP2AddOrChangeEmail(
              phoneOrEmail,
            );

      res.handle(
        onSuccess: (data) {
          lastRequestAt = DateTime.now();
          tokenOTP = data['tokenOTP'] ?? '';
          expiredInTime.value = otpExpireDuration;
          startTimer();
        },
        onFailed: _onResendOTPFailed,
      );
    } finally {
      DialogLoader.hide();
    }
  }

  Future<void> verifyOTP2AddOrChangePhoneOrEmail(String otpCode) async {
    try {
      DialogLoader.show();
      final res = isPhone
          ? await accountRepository.verifyPhoneOTP2AddOrChangePhone(
              otpCode: otpCode,
              tokenOTP: tokenOTP,
            )
          : await accountRepository.verifyEmailOTP2AddOrChangeEmail(
              otpCode: otpCode,
              tokenOTP: tokenOTP,
            );

      res.handle(
        onSuccess: (data) {
          FailedRequestToast.show(data);
          final u = data['user'] as Map<String, dynamic>?;
          if (u != null) {
            UserService.instance.setMyUserModel = UserModel.fromMap(u);
          }
          Get.until((r) => Get.currentRoute == RouteName.settingScreen);
        },
        onFailed: _onVerifyFailed,
      );
    } finally {
      DialogLoader.hide();
    }
  }

  Future<void> resendOTP2ResetPassword() async {
    await requestOTP2ResetPassword();
  }

  Future<void> requestOTP2ResetPassword() async {
    try {
      otpExpired(false);
      wrongVerify(false);
      tooManyAttemptsToVerifyOTP(false);
      key.currentState?.validate();

      DialogLoader.show();
      final res = isPhone
          ? await accountRepository.requestPhoneOTP2ResetPassword()
          : await accountRepository.requestEmailOTP2ResetPassword();

      res.handle(
        onSuccess: (data) {
          otpExpired(false);
          lastRequestAt = DateTime.now();
          tokenOTP = data['tokenOTP'] ?? '';
          expiredInTime.value = Duration(seconds: 60);
          startTimer();
        },
        onFailed: _onResendOTPFailed,
      );
    } finally {
      DialogLoader.hide();
    }
  }

  Future<void> verifyOTP2ResetPassword(String otpCode) async {
    try {
      DialogLoader.show();
      final res = isPhone
          ? await accountRepository.verifyPhoneOTP2ResetPassword(
              otpCode: otpCode,
              tokenOTP: tokenOTP,
            )
          : await accountRepository.verifyEmailOTP2ResetPassword(
              otpCode: otpCode,
              tokenOTP: tokenOTP,
            );
      res.handle(
        onSuccess: (data) {
          GoRoutes(routeName: RouteName.settingResetPasswordScreen).toNamed();
        },
        onFailed: _onVerifyFailed,
      );
    } finally {
      DialogLoader.hide();
    }
  }

  void _onResendOTPFailed(int statusCode, Map<String, dynamic> data) {
    switch (statusCode) {
      case 429:
        Future.delayed(
          Duration(milliseconds: 500),
          () => OtpExceedDialog(onOk: () => routeBack()).show(),
        );
        break;
      default:
        FailedRequestToast.show(data);
        break;
    }
  }

  void _onVerifyFailed(int statusCode, Map<String, dynamic> data) {
    switch (statusCode) {
      case 401:
        wrongVerify(true);
        Future.delayed(Duration(milliseconds: 300), () {
          key.currentState!.validate();
        });
        break;
      case 409:
        otpExpired(true);
        Future.delayed(Duration(milliseconds: 300), () {
          key.currentState!.validate();
        });
        break;
      case 429:
        tooManyAttemptsToVerifyOTP(true);
        Future.delayed(Duration(milliseconds: 300), () {
          key.currentState!.validate();
        });
        break;
      default:
        FailedRequestToast.show(data);
        break;
    }
  }
}

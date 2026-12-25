import 'package:get/get.dart';
import '../../account.dart';

class ConfirmOtpScreen extends GetView<ConfirmOtpController> {
  const ConfirmOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AppScaffold(
        appBar: AppAppBar(
          leading: CustomBackButton(
            onTap: () async {
              final result = await ConfirmDialog(
                title: LocaleKeys.titleLeaveOTP,
                description: LocaleKeys.descLeaveOTP,
                labelOkay: LocaleKeys.leave,
                labelCancel: LocaleKeys.cancel,
                onCancel: routeBack,
                onOkay: () {
                  routeBack(result: 1);
                },
              ).show();
              if (result != null) routeBack();
            },
          ),
          title: AppBarTitleText(title: LocaleKeys.confirmOTPcode),
        ),
        body: ListView(
          padding: .symmetric(horizontal: 15),
          children: [
            const SizedBox(height: 30),
            AppText(
              text:
                  '${LocaleKeys.otpDescriptionLeft.tr} ${controller.isPhone ? '+${formatPhoneNumber(controller.phoneOrEmail)}' : controller.phoneOrEmail} ${LocaleKeys.otpDescriptionRight.tr}',
              enableElipsis: false,
              fontSize: 12.5,
            ),
            const SizedBox(height: 30),
            GetX<ConfirmOtpController>(
              builder: (con) {
                return Form(
                  key: con.key,
                  child: OTPWidget(
                    otpExpired: con.otpExpired.value,
                    lastRequestAt: con.lastRequestAt,
                    tooManyAttempts: con.tooManyAttemptsToVerifyOTP.value,
                    wrongVerify: con.wrongVerify.value,
                    showResponsedIcon: con.showReponsedIcon.value,
                    isLoading: con.isVerifying.value,
                    isSuccess: con.isSuccess.value,
                    animationController: con.animationController,
                    focusNode: con.focusNode,
                    timeRamaining: con.expiredInTime.value,
                    isExpired: con.expiredInTime.value == Duration.zero,
                    onResendOTP: () => con.resendOTP(),
                    onCompleted: (otpCode) {
                      con.focusNode.unfocus();
                      con.verifyOTP(otpCode);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

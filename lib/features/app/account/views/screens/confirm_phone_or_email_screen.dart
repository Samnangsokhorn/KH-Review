import 'package:get/get.dart';
import '../../account.dart';

class ConfirmPhoneOrEmailScreen extends GetView<ConfirmPhoneOrEmailController> {
  const ConfirmPhoneOrEmailScreen({super.key});

  String get appBarTitle {
    var title = '';
    if (controller.isPhone) {
      title = LocaleKeys.confirmPhoneNumber.tr;
    } else {
      title = LocaleKeys.confirmEmail.tr;
    }
    return title;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(title: AppBarTitleText(title: appBarTitle)),
      body: ListView(
        padding: .symmetric(horizontal: 10),
        children: [
          const SizedBox(height: 35),
          AppText(
            text:
                '${LocaleKeys.otpDescriptionLeft.tr} ${controller.isPhone ? '+${formatPhoneNumber(controller.phoneOrEmail)}' : controller.phoneOrEmail}',
            enableElipsis: false,
            textAlign: .center,
            fontSize: 11.5,
          ),
          const SizedBox(height: 20),
          AppButton(
            text: LocaleKeys.continueStr,
            onTap: () {
              GoRoutes(
                routeName: RouteName.confirmOtpScreen,
                arguments: {
                  'isPhone': controller.isPhone,
                  'isResetPassword': true,
                  'phoneOrEmail': controller.phoneOrEmail,
                },
              ).toNamed();
            },
          ),
        ],
      ),
    );
  }
}

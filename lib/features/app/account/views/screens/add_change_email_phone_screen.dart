import 'package:get/get.dart';
import '../../account.dart';

class AddChangeEmailPhoneScreen extends GetView<AddChangeEmailPhoneController> {
  const AddChangeEmailPhoneScreen({super.key});

  bool get isPhone => controller.isPhone;

  bool get isAdd => controller.isAdd;

  GlobalKey<FormState> get formKey => controller.formKey;

  TextEditingController get textCtl => controller.textCtl;

  String get appBarTitle {
    var title = '';
    if (isPhone) {
      title = isAdd
          ? LocaleKeys.addPhoneNumber.tr
          : LocaleKeys.changePhoneNumber.tr;
    } else {
      title = isAdd ? LocaleKeys.connectEmail.tr : LocaleKeys.changeEmail.tr;
    }

    return title;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(title: AppBarTitleText(title: appBarTitle)),
      body: Form(
        key: formKey,
        child: ListView(
          padding: .symmetric(horizontal: 10),
          children: [
            SizedBox(height: 30),
            AppTextField(
              controller: textCtl,
              validator: (v) =>
                  isPhone ? ValidatorUtil.phone(v) : ValidatorUtil.email(v),
              prefixIcon: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                alignment: .center,
                curve: Curves.fastOutSlowIn,
                width: isPhone ? 85 : 30,
                child: SingleChildScrollView(
                  scrollDirection: .horizontal,
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      Padding(
                        padding: isPhone ? .symmetric(horizontal: 8) : .zero,
                        child: isPhone
                            ? SvgWidget(svg: AssetSVG.khmerFlag)
                            : SvgWidget(svg: AssetSVG.gmail),
                      ),
                      if (isPhone)
                        AppText(
                          text: '+855',
                          enableResponsive: false,
                          fontSize: 18,
                          fontWeight: .w500,
                        ),
                    ],
                  ),
                ),
              ),
              labelText: isPhone
                  ? LocaleKeys.pleaseEnterPhoneNumber
                  : LocaleKeys.pleaseEnterEmail,
              isPrefixIconWithBG: !isPhone,
            ),
            SizedBox(height: 20),
            AppButton(
              text: LocaleKeys.next,
              onTap: () {
                if (formKey.currentState!.validate()) {
                  dismissKeyboard();
                  controller.requestOTP();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

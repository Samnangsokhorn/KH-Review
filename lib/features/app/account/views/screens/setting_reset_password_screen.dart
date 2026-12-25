import 'package:get/get.dart';
import '../../account.dart';

class SettingResetPasswordScreen
    extends GetView<SettingResetPasswordController> {
  const SettingResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            routeBack();
          },
          icon: Icon(Icons.arrow_back, color: AppColors.black),
          tooltip: 'Back',
        ),
        elevation: 0,
        backgroundColor: AppColors.white,
        title: AppBarTitleText(title: LocaleKeys.setNewPassword),
      ),
      body: Form(
        key: controller.key,
        child: Padding(
          padding: defaultAuthMargin,
          child: Column(
            crossAxisAlignment: .start,
            children: [
              const SizedBox(height: 10),
              Obx(
                () => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    AppTextField(
                      controller: controller.passwordController,
                      obscureText: controller.isSecurePassword.value,
                      onSuffixIconTap: () =>
                          controller.changePassVisibleStatus(),
                      prefixIcon: const SvgWidget(svg: AssetSVG.lock),
                      suffixIcon: SvgWidget(
                        svg: controller.isSecurePassword.value
                            ? AssetSVG.hide
                            : AssetSVG.eye,
                      ),
                      validator: ValidatorUtil.password,
                      labelText: LocaleKeys.newPassword,
                      isRequired: true,
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      controller: controller.cPasswordController,
                      onSuffixIconTap: () =>
                          controller.changeCPassVisibleStatus(),
                      obscureText: controller.isSecureCPassword.value,
                      prefixIcon: const SvgWidget(svg: AssetSVG.lock),
                      suffixIcon: SvgWidget(
                        svg: controller.isSecureCPassword.value
                            ? AssetSVG.hide
                            : AssetSVG.eye,
                      ),
                      labelText: LocaleKeys.confirmNewPassword,
                      isRequired: true,
                      validator: (v) => ValidatorUtil.comfirmPassword(
                        v: v,
                        passwordController: controller.passwordController,
                        cPasswordController: controller.cPasswordController,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              AppGradientButton(
                text: LocaleKeys.setNewPassword,
                onTap: () {
                  if (controller.key.currentState!.validate()) {
                    dismissKeyboard();
                    controller.resetPassword();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

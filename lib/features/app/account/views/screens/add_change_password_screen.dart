import 'package:get/get.dart';
import '../../account.dart';

class AddChangePasswordScreen extends GetView<AddChangePasswordController> {
  const AddChangePasswordScreen({super.key});

  bool get hasEmail => controller.hasEmail;

  bool get hasPhone => controller.hasPhone;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(
        title: AppBarTitleText(
          title: controller.isAdd
              ? LocaleKeys.addPassword
              : LocaleKeys.changePassword,
        ),
      ),
      body: GetX<AddChangePasswordController>(
        builder: (con) {
          return Form(
            key: con.formKey,
            child: ListView(
              padding: const .symmetric(horizontal: 10),
              children: [
                const SizedBox(height: 35),
                AppTextField(
                  controller: con.passwordController,
                  obscureText: con.isPasswordSecure.value,
                  onSuffixIconTap: () {
                    con.setPasswordSecure = !con.isPasswordSecure.value;
                  },
                  prefixIcon: const SvgWidget(svg: AssetSVG.lock),
                  suffixIcon: SvgWidget(
                    svg: con.isPasswordSecure.value
                        ? AssetSVG.hide
                        : AssetSVG.eye,
                  ),
                  validator: ValidatorUtil.password,
                  labelText: LocaleKeys.password,
                  isRequired: true,
                ),
                const SizedBox(height: 10),
                AppTextField(
                  controller: con.newPasswordController,
                  labelText: con.isAdd
                      ? LocaleKeys.confirmPassword
                      : LocaleKeys.enterNewPassword,
                  isRequired: true,
                  prefixIcon: const SvgWidget(svg: AssetSVG.lock),
                  suffixIcon: SvgWidget(
                    svg: con.isNewPasswordSecure.value
                        ? AssetSVG.hide
                        : AssetSVG.eye,
                  ),
                  obscureText: con.isNewPasswordSecure.value,
                  onSuffixIconTap: () {
                    con.setNewPasswordSecure = !con.isNewPasswordSecure.value;
                  },
                  validator: (v) => con.isAdd
                      ? ValidatorUtil.comfirmPassword(
                          v: v,
                          passwordController: con.passwordController,
                          cPasswordController: con.newPasswordController,
                        )
                      : ValidatorUtil.password(v),
                ),
                if (!con.isAdd) ...[
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: con.cPasswordController,
                    onSuffixIconTap: () {
                      con.setNewCPasswordSecure =
                          !con.isNewCPasswordSecure.value;
                    },
                    obscureText: con.isNewCPasswordSecure.value,
                    prefixIcon: const SvgWidget(svg: AssetSVG.lock),
                    suffixIcon: SvgWidget(
                      svg: con.isNewCPasswordSecure.value
                          ? AssetSVG.hide
                          : AssetSVG.eye,
                    ),
                    labelText: LocaleKeys.enterConfirmPassword,
                    isRequired: true,
                    validator: (v) => ValidatorUtil.comfirmPassword(
                      v: v,
                      passwordController: con.newPasswordController,
                      cPasswordController: con.cPasswordController,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                AppGradientButton(
                  radius: 45,
                  text: con.isAdd
                      ? LocaleKeys.addPassword
                      : LocaleKeys.changePassword,
                  onTap: () {
                    if (con.formKey.currentState!.validate()) {
                      con.addOrChangePassword();
                    }
                  },
                ),
                const SizedBox(height: 20),
                if (!con.isAdd && (hasEmail || hasPhone)) ...[
                  AppText(
                    text:
                        '${LocaleKeys.forgetPasswordPrefix.tr}${hasPhone ? ' ${LocaleKeys.phoneNumber.tr}' : ''} ${hasPhone && hasEmail ? ' ${LocaleKeys.or.tr}' : ''} ${hasEmail ? ' ${LocaleKeys.email.tr}' : ''}',
                    enableElipsis: false,
                    textAlign: .center,
                    fontSize: 11,
                    color: AppColors.black.withValues(alpha: 0.7),
                  ),
                  if (hasPhone) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          GoRoutes(
                            routeName: RouteName.confirmPhoneOrEmailScreen,
                            arguments: {
                              'isPhone': true,
                              'phoneOrEmail': checkNull(con.userModel?.phone),
                            },
                          ).toNamed();
                        },
                        child: Container(
                          padding: .symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlue,
                            borderRadius: .circular(45),
                          ),
                          child: Row(
                            mainAxisSize: .min,
                            children: [
                              SvgWidget(svg: AssetSVG.resetPasswordByPhone),
                              const SizedBox(width: 8),
                              AppText(
                                text: LocaleKeys.resetPasswordWithPhoneNumber,
                                enableElipsis: false,
                                textAlign: .center,
                                fontSize: 11,
                                color: AppColors.black.withValues(alpha: 0.7),
                                fontWeight: .w600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (hasEmail) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          GoRoutes(
                            routeName: RouteName.confirmPhoneOrEmailScreen,
                            arguments: {
                              'isPhone': false,
                              'phoneOrEmail': checkNull(con.userModel?.email),
                            },
                          ).toNamed();
                        },
                        child: Container(
                          padding: .symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlue,
                            borderRadius: .circular(45),
                          ),
                          child: Row(
                            mainAxisSize: .min,
                            children: [
                              SvgWidget(svg: AssetSVG.resetPasswordByEmail),
                              const SizedBox(width: 8),
                              AppText(
                                text: LocaleKeys.resetPasswordWithEmail,
                                enableElipsis: false,
                                textAlign: .center,
                                fontSize: 11,
                                color: AppColors.black.withValues(alpha: 0.7),
                                fontWeight: .w600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

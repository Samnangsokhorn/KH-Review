import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../account.dart';

class SettingScreen extends GetView<SettingController> {
  const SettingScreen({super.key});

  UserModel? get userModel => controller.userModel;

  @override
  Widget build(BuildContext context) {
    final systemIsDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return AppScaffold(
      appBar: const AppAppBar(
        title: AppBarTitleText(title: LocaleKeys.setting),
      ),
      body: GetBuilder<SettingController>(
        builder: (con) {
          return Padding(
            padding: const .all(10.0),
            child: ListView(
              children: [
                const AppText(
                  text: LocaleKeys.settingAndActivities,
                  fontSize: 12.5,
                  fontWeight: .w600,
                ),
                const SizedBox(height: 10),
                AppCard(
                  radius: 15,
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: AssetSVG.menuUserEdit,
                        label: LocaleKeys.editProfile,
                        onTap: () {
                          GoRoutes(
                            routeName: RouteName.userInfoScreen,
                          ).toNamed();
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        onTap: () {
                          final changeLan = ChangeLanguageBottomSheet();
                          changeLan.show();
                        },
                        icon: AssetSVG.menuChangeLanguage,
                        label: LocaleKeys.changeLanguage,
                        trailing: Row(
                          mainAxisSize: .min,
                          children: [
                            SvgWidget(
                              svg: AppTranslationController.find.isENG
                                  ? AssetSVG.englandFlag
                                  : AssetSVG.khmerFlag,
                            ),
                            const SizedBox(width: 10),
                            AppText(
                              text: AppTranslationController.find.isENG
                                  ? LocaleKeys.english
                                  : LocaleKeys.khmer,
                              fontSize: 12.5,
                            ),
                          ],
                        ),
                      ),
                      _divider(),
                      GestureDetector(
                        onTap: () {
                          ThemeBottomSheet().show();
                        },
                        child: Container(
                          padding: const .symmetric(
                            horizontal: 10,
                            vertical: 15,
                          ),
                          color: AppColors.transparent,
                          child: Row(
                            children: [
                              Icon(Icons.dark_mode),
                              Gap(10),
                              AppText(
                                text: 'Appearance',
                                fontSize: 12,
                                fontWeight: .w500,
                              ),
                              Spacer(),
                              GetBuilder<AppThemeController>(
                                builder: (c) {
                                  return AppText(
                                    text: c.themeMode == .dark
                                        ? 'Dark'
                                        : c.themeMode == .light
                                        ? 'Light'
                                        : 'Auto (${systemIsDark ? 'Dark' : 'Light'})',
                                    fontSize: 12,
                                    fontWeight: .w500,
                                    color: AppColors.primary,
                                  );
                                },
                              ),
                              Gap(10),

                              SvgWidget(
                                svg: AssetSVG.arrowForward,
                                width: 18,
                                height: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const AppText(
                  text: LocaleKeys.accountSecurity,
                  fontSize: 12.5,
                  fontWeight: .w600,
                ),
                const SizedBox(height: 10),
                AppCard(
                  radius: 15,
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: AssetSVG.menuEmail,
                        label: LocaleKeys.email,
                        trailing: AppText(
                          text: userModel?.hasEmail == true
                              ? maskEmail(checkNull(userModel?.email))
                              : LocaleKeys.addEmail.tr,
                          fontSize: 12,
                        ),
                        onTap: () async {
                          await GoRoutes(
                            routeName: RouteName.addChangeEmailPhoneScreen,
                            arguments: {
                              'isPhone': false,
                              'isAdd': userModel?.hasEmail != true,
                            },
                          ).toNamed();
                          con.update();
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        icon: AssetSVG.menuPhone,
                        label: LocaleKeys.phoneNumber,
                        trailing: Row(
                          children: [
                            if (userModel?.hasPhone == false) ...[
                              const Icon(
                                Icons.error_outline,
                                color: AppColors.red,
                                size: 17,
                              ),
                              const SizedBox(width: 8),
                            ],
                            AppText(
                              text: userModel?.hasPhone == true
                                  ? '+${maskPhoneNumber(checkNull(userModel?.phone))}'
                                  : LocaleKeys.addPhone.tr,
                              fontSize: 12,
                            ),
                          ],
                        ),
                        onTap: () async {
                          await GoRoutes(
                            routeName: RouteName.addChangeEmailPhoneScreen,
                            arguments: {
                              'isPhone': true,
                              'isAdd': userModel?.hasPhone != true,
                            },
                          ).toNamed();
                          con.update();
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        icon: AssetSVG.menuPassword,
                        label: LocaleKeys.password,
                        onTap: () {
                          GoRoutes(
                            routeName: RouteName.addChangePasswordScreen,
                            arguments: {
                              'isAdd': userModel?.hasPassword != true,
                            },
                          ).toNamed();
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        icon: AssetSVG.menuDeleteAccount,
                        label: LocaleKeys.deleteAccount,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ..._buildSocialSection(con),
                const AppText(
                  text: LocaleKeys.other,
                  fontSize: 12.5,
                  fontWeight: .w600,
                ),
                const SizedBox(height: 10),
                AppCard(
                  radius: 15,
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: AssetSVG.menuTermCondition,
                        label: LocaleKeys.termCondition,
                        onTap: () {
                          GoRoutes(
                            routeName: RouteName.termConditionScreen,
                          ).toNamed();
                        },
                      ),
                      _divider(),
                      _buildMenuItem(
                        icon: AssetSVG.logout,
                        label: LocaleKeys.logout,
                        color: AppColors.red,
                        onTap: () {
                          final myDialog = ConfirmDialog(
                            description: LocaleKeys.descLogout,
                            labelCancel: LocaleKeys.cancel,
                            labelOkay: LocaleKeys.logout,
                            onCancel: routeBack,
                            okayColor: AppColors.red,
                            onOkay: () {
                              AuthenticationService.instance.logout();
                            },
                          );
                          myDialog.show();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _divider() => Padding(
    padding: const .symmetric(horizontal: 15),
    child: Divider(
      color: AppColors.whiteDarker.withValues(alpha: 0.1),
      height: 0,
    ),
  );

  Widget _buildMenuItem({
    required String icon,
    required String label,
    Color? color,
    Widget? trailing,
    VoidCallback? onTap,
  }) => GestureDetector(
    onTap: () {
      onTap?.call();
    },
    child: Container(
      color: AppColors.transparent,
      padding: const .symmetric(vertical: 15, horizontal: 10),
      child: Row(
        spacing: 10,
        children: [
          SvgWidget(svg: icon, color: color ?? HexColor.fromHex('#3C4D62')),
          Expanded(
            child: AppText(text: label, color: color, enableElipsis: false),
          ),
          ?trailing,
          const SvgWidget(svg: AssetSVG.arrowForward, width: 18, height: 18),
        ],
      ),
    ),
  );

  List<Widget> _buildSocialSection(SettingController con) {
    var user = con.userModel;

    bool canUnlinkGoogle =
        user?.hasEmail == true ||
        user?.hasPhone == true ||
        user?.isLinkedWithApple == true;

    bool canUnlinkApple =
        user?.hasEmail == true ||
        user?.hasPhone == true ||
        user?.isLinkedWithGoogle == true;

    bool isLinkedWithGoogle = user?.isLinkedWithGoogle == true;

    bool isLinkedWithApple = user?.isLinkedWithApple == true;

    Widget googleWidget = Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: .circular(10),
          ),
          padding: const .symmetric(vertical: 8, horizontal: 12),
          child: Row(
            mainAxisSize: .min,
            children: [
              const SvgWidget(svg: AssetSVG.google),
              if (!isLinkedWithGoogle) ...[
                const SizedBox(width: 10),
                const AppText(text: LocaleKeys.google, color: AppColors.black),
              ],
            ],
          ),
        ),
        if (!isLinkedWithGoogle) const Spacer(),
        if (isLinkedWithGoogle) ...[
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              text: maskEmail(checkNull(user?.google?.email)),
              color: AppColors.black,
              fontSize: 14,
              enableResponsive: false,
            ),
          ),
        ],
        ToggleSocialLinkButton(
          isLinked: con.userModel?.isLinkedWithGoogle ?? false,
          oAuth: .google,
          onLink: () {
            con.linkAccountWithGoogle();
          },
          onUnLink: () {
            if (canUnlinkGoogle) {
              con.unLinkGoogle();
            } else {
              _showCantUnlinkBottomSheet();
            }
          },
        ),
      ],
    );

    Widget appleWidget = Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: .circular(10),
          ),
          padding: const .symmetric(vertical: 8, horizontal: 12),
          child: Row(
            mainAxisSize: .min,
            children: [
              const Icon(Icons.apple, color: AppColors.black),
              if (!isLinkedWithApple) ...[
                const SizedBox(width: 10),
                const AppText(text: LocaleKeys.apple, color: AppColors.black),
              ],
            ],
          ),
        ),
        if (!isLinkedWithApple) const Spacer(),
        if (isLinkedWithApple) ...[
          const SizedBox(width: 10),
          Expanded(
            child: AppText(
              text: checkNull(user?.apple?.email).isNotEmpty
                  ? maskEmail(checkNull(user?.apple?.email))
                  : '',
              color: AppColors.black,
              fontSize: 14,
              enableResponsive: false,
            ),
          ),
        ],
        ToggleSocialLinkButton(
          isLinked: con.userModel?.isLinkedWithApple ?? false,
          oAuth: .apple,
          onLink: () {
            con.linkAccountWithApple();
          },
          onUnLink: () {
            if (canUnlinkApple) {
              con.unLinkApple();
            } else {
              _showCantUnlinkBottomSheet();
            }
          },
        ),
      ],
    );

    return [
      const AppText(
        text: LocaleKeys.linkAccountWithSocial,
        fontSize: 12.5,
        fontWeight: .w600,
      ),
      const SizedBox(height: 10),
      AppCard(
        radius: 15,
        padding: const .symmetric(horizontal: 10),
        child: Column(
          children: [
            const SizedBox(height: 5),
            googleWidget,
            if (Platform.isIOS) ...[
              Divider(color: AppColors.black.withValues(alpha: 0.1)),
              appleWidget,
            ],
            const SizedBox(height: 5),
          ],
        ),
      ),
      const SizedBox(height: 20),
    ];
  }

  void _showCantUnlinkBottomSheet() {
    AppBottomSheet(
      child: Padding(
        padding: const .symmetric(horizontal: 15),
        child: Column(
          mainAxisSize: .min,
          children: [
            Image.asset(AssetImages.cantUnlink, width: 220, height: 220),
            const AppText(
              text: 'Add phone or email first',
              fontWeight: .w600,
              fontSize: 13.5,
            ),
            const SizedBox(height: 10),
            const AppText(
              text:
                  'Before unlinking this social account, please add a phone number or email so you can log in to your account later.',
              fontSize: 12,
              enableElipsis: false,
              textAlign: .center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: .infinity,
              child: AppButton(
                text: LocaleKeys.okay,
                backgroundColor: AppColors.blueDarker,
                radius: 15,
                onTap: () {
                  routeBack();
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ).show();
  }
}

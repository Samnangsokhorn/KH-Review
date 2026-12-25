import 'package:get/get.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import '../../account.dart';

const _backgroundAspectRatio = 1.8;

class UserInfoScreen extends GetView<UserInfoController> {
  const UserInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: GetX<UserInfoController>(
        builder: (_) {
          return Stack(
            children: [
              _buildProfileBackground(context),
              ListView(
                children: [
                  SizedBox(height: getBackgroundHeight(context) - 170),
                  GetBuilder<AccountController>(
                    tag: controller.tag,
                    builder: (con) {
                      return MyProfileAvatar(
                        width: 100,
                        height: 100,
                        isWithUpdatingState: false,
                        onTap: () {
                          ImagePickerBottomSheet(
                            context,
                            bgColor: Theme.of(
                              context,
                            ).bottomSheetTheme.backgroundColor,
                            onSelected: (file) {
                              con.uploadProfile(File(file.path));
                            },
                          ).show();
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      ImagePickerBottomSheet(
                        context,
                        bgColor: Theme.of(
                          context,
                        ).bottomSheetTheme.backgroundColor,
                      ).show();
                    },
                    child: Center(
                      child: AppText(
                        text: LocaleKeys.changePhoto,
                        color: AppColors.blueDarker,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  GetBuilder<UsernameSuggestionController>(
                    tag: TagUtil.create('update-profile'),
                    builder: (ctl) {
                      return GetX<UserInfoController>(
                        builder: (con) {
                          return _buildTextField(
                            context,
                            enabled: true,
                            focusNode: con.usernameFocusNode,
                            showHelper: con.showUsernameHelper.value,
                            labelTitle: LocaleKeys.username,
                            onChanged: (value) =>
                                con.usernameDebouncer.execute(),
                            hintText:
                                UserService.instance.myUserModel?.userName ??
                                LocaleKeys.pleaseEnterUsername,
                            ctl: con.usernameCtl,
                            helperText:
                                '${LocaleKeys.prefixUsernameDesc.tr} ${checkNull(UserService.instance.myUserModel?.userName)} ${LocaleKeys.suffixUsernameDesc.tr}',
                            onTap: () {
                              con.usernameFocusNode.requestFocus();
                            },
                            isError:
                                con.validateUsername.isNotEmpty ||
                                ctl.listUserNameSuggestion.isNotEmpty,
                            suffix: SizedBox(
                              width: 18,
                              height: 18,
                              child: ctl.isLoading ? const AppLoading() : null,
                            ),
                          );
                        },
                      );
                    },
                  ),
                  if (controller.validateUsername.isNotEmpty)
                    Padding(
                      padding: const .only(left: 15, right: 15, top: 5),
                      child: AppText(
                        text: controller.validateUsername.value,
                        fontSize: 10,
                        enableElipsis: false,
                        color: AppColors.red,
                      ),
                    ),
                  const SizedBox(height: 5),
                  GetBuilder<UsernameSuggestionController>(
                    tag: TagUtil.create('update-profile'),
                    builder: (ctl) {
                      return Padding(
                        padding: const .symmetric(horizontal: 15),
                        child: UsernameSuggestionWidget(
                          listUserNameSuggestion: ctl.listUserNameSuggestion,
                          index: ctl.selectedUsername,
                          showListUsername:
                              ctl.listUserNameSuggestion.isNotEmpty &&
                              controller.usernameCtl.text.isNotEmpty,
                          onSelectedUsername: (i) {
                            ctl.selectUsername(
                              ctl.listUserNameSuggestion[i],
                              i,
                            );
                            ctl.refreshUsernameSuggestion();
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    context,
                    labelTitle: 'Bio',
                    hintText: LocaleKeys.writeAboutYourself,
                    enabled: true,
                    maxLines: 5,
                    ctl: controller.bioCtl,
                    maxLetterCount: controller.maxBioLetterCount,
                    letterCount: controller.bioLetterCount.value,
                    focusNode: controller.bioFocusNode,
                    onTap: () {
                      controller.bioFocusNode.requestFocus();
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    context,
                    focusNode: controller.nicknameFocusNode,
                    showHelper: controller.showNicknameHelper.value,
                    labelTitle: LocaleKeys.nickname,
                    hintText: UserService.instance.myUserModel?.nickname ?? '',
                    ctl: controller.nicknameCtl,
                    enabled: true,
                    helperText: LocaleKeys.nicknameDesc,
                    onTap: () {
                      controller.nicknameFocusNode.requestFocus();
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    context,

                    labelTitle: LocaleKeys.gender,
                    hintText:
                        UserService.instance.myUserModel?.gender ??
                        LocaleKeys.pleaseChooseGender,
                    ctl: controller.genderCtl.value,
                    onTap: () {
                      GenderBottomSheet(
                        onSelectedGender: (gender) {
                          controller.genderCtl.value.text = gender.label.tr;
                        },
                      ).show();
                    },
                  ),

                  const SizedBox(height: 10),
                  _buildTextField(
                    context,
                    labelTitle: LocaleKeys.dateOfBirth,
                    hintText: UserService.instance.myUserModel?.dob != null
                        ? DateUtil.formatMDY(
                            UserService.instance.myUserModel?.dob,
                          )
                        : LocaleKeys.pleaseChooseDOB,
                    ctl: controller.dobCtl,
                    onTap: () {
                      final dobBottomSheet = DateOfBirthBottomSheet(
                        onSelected: (selectedDateTime) {
                          controller.dobCtl.text = DateUtil.formatMDY(
                            selectedDateTime,
                          );
                          routeBack();
                        },
                      );
                      dobBottomSheet.show();
                    },
                  ),

                  const SizedBox(height: 10),
                  _buildTextField(
                    context,
                    labelTitle: LocaleKeys.province,
                    hintText: LocaleKeys.addYourProvince,
                    ctl: controller.provinceCtl.value,
                    onTap: () {
                      ProvinceBottomSheet.show(
                        provinceModel: controller.selectedProvince,
                        onSelected: (province) {
                          controller.selectedProvince = province;
                          controller.provinceCtl.value.text = checkNull(
                            AppTranslationController.find.isENG
                                ? province.provinceEn
                                : province.provinceKh,
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  double getBackgroundHeight(BuildContext context) =>
      (MediaQuery.of(context).size.width / _backgroundAspectRatio) +
      MediaQuery.of(context).viewPadding.top;

  AppAppBar _buildAppBar() => AppAppBar(
    leading: Padding(
      padding: const .symmetric(horizontal: 8),
      child: CircleAvatar(
        backgroundColor: AppColors.black.withValues(alpha: 0.3),
        child: IconButton(
          onPressed: () {
            if (controller.isChanged) {
              ConfirmDialog(
                description: LocaleKeys.descDiscardAndLeave,
                labelOkay: LocaleKeys.okay,
                labelCancel: LocaleKeys.cancel,
                onCancel: routeBack,
                onOkay: () {
                  routeBack();
                  routeBack();
                },
              ).show();
            } else {
              routeBack();
            }
          },
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back, color: AppColors.white),
        ),
      ),
    ),
    actions: [
      GetBuilder<UserInfoController>(
        builder: (con) {
          if (con.isChanged &&
              con.isRequiredFieldNotEmpty &&
              con.isValidUsernameToChange) {
            return Padding(
              padding: const .symmetric(horizontal: 8),
              child: CircleAvatar(
                backgroundColor: AppColors.black.withValues(alpha: 0.3),
                child: IconButton(
                  onPressed: () => con.updateUserInfo(),
                  icon: Icon(Icons.check, color: AppColors.white),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    ],
    title: Container(
      padding: const .symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: .circular(23),
        color: AppColors.black.withValues(alpha: 0.3),
      ),
      child: AppText(
        text: LocaleKeys.editProfile,
        color: AppColors.white,
        fontSize: 12.5,
      ),
    ),
    backgroundColor: AppColors.transparent,
  );

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController ctl,
    required String labelTitle,
    required String hintText,
    int? maxLines,
    bool enabled = false,
    VoidCallback? onTap,
    int letterCount = 0,
    int maxLetterCount = 0,
    String? helperText,
    bool showHelper = true,
    void Function(String value)? onChanged,
    FocusNode? focusNode,
    String? Function(String?)? validator,
    bool isError = false,
    Widget? suffix,
  }) => AnimatedSize(
    duration: Duration(milliseconds: 250),
    curve: Curves.fastOutSlowIn,
    alignment: .topCenter,
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        GestureDetector(
          onTap: () => onTap?.call(),
          child: Container(
            margin: const .symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).inputDecorationTheme.fillColor,
              borderRadius: .circular(12),
              border: isError
                  ? .all(color: AppColors.red)
                  : .all(
                      color:
                          Theme.of(context)
                              .inputDecorationTheme
                              .enabledBorder
                              ?.borderSide
                              .color ??
                          HexColor.fromHex('#DCE7F5'),
                    ),
            ),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const .symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      AppText(
                        text: labelTitle,
                        color: isError
                            ? AppColors.red
                            : HexColor.fromHex('#71808F'),
                        fontSize: 12,
                      ),
                      Visibility(
                        visible: maxLetterCount > 0,
                        child: AppText(
                          text: '$letterCount/$maxLetterCount',
                          color: HexColor.fromHex('#71808F'),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (maxLines != null && maxLines > 1)
                  const SizedBox(height: 15),
                SizedBox(
                  child: ClipRRect(
                    borderRadius: .circular(12),
                    child: TextFormField(
                      validator: validator,
                      focusNode: focusNode,
                      onChanged: (value) {
                        onChanged?.call(value);
                      },
                      controller: ctl,
                      scrollPadding: .zero,
                      maxLines: maxLines,
                      enabled: enabled,
                      style: AppTextStyle(
                        fontWeight: .w500,
                        color: Theme.of(context).textTheme.displayMedium?.color,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.transparent,
                        hintStyle: Theme.of(context)
                            .inputDecorationTheme
                            .hintStyle
                            ?.copyWith(
                              color: HexColor.fromHex('#9AABC2'),
                              fontSize: 16,
                              fontWeight: .w500,
                            ),

                        hintText: hintText.tr,
                        contentPadding: const .symmetric(horizontal: 10),
                        border: .none,
                        enabledBorder: .none,
                        focusedBorder: .none,
                        errorBorder: .none,
                        suffix: suffix,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showHelper && helperText != null) ...[
          const SizedBox(height: 3),
          Padding(
            padding: const .symmetric(horizontal: 15),
            child: AppText(
              text: helperText,
              fontSize: 10,
              enableElipsis: false,
              color: Theme.of(
                context,
              ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _buildProfileBackground(BuildContext context) {
    final color = Theme.of(context).scaffoldBackgroundColor;
    return SizedBox(
      height: getBackgroundHeight(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const .only(bottom: 1.5),
              child: GetBuilder<AccountController>(
                tag: controller.tag,
                builder: (_) => CustomCachedImage(
                  image: checkNull(
                    UserService.instance.myUserModel?.profilePicture,
                  ),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: .topCenter,
                end: .bottomCenter,
                colors: [
                  color.withValues(alpha: 0.0),
                  color.withValues(alpha: 0.42),
                  color.withValues(alpha: 0.54),
                  color.withValues(alpha: 0.7),
                  color,
                ],
              ),
            ),
          ),
          ClipRect(
            child: BackdropFilter(
              filter: .blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }
}

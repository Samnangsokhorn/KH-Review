import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/app/account/view_models/account_controller.dart';
import 'package:travel_project/features/app/account/views/widgets/row_request_button.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/shared/bottom_sheet/image_picker_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/others/my_profile_avatar.dart';
import 'package:travel_project/core/widgets/text/app_rich_text.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class MyProfileInfoWidget extends StatelessWidget {
  const MyProfileInfoWidget({super.key, required this.accountCtl});

  final AccountController accountCtl;

  UserModel? get userModel => UserService.instance.myUserModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        SizedBox(height: 10),
        Flexible(
          child: Padding(
            padding: const .symmetric(horizontal: 10),
            child: Row(
              children: [
                MyProfileAvatar(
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
                        accountCtl.uploadProfile(File(file.path));
                      },
                    ).show();
                  },
                ),
                Flexible(
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: AppText(
                              text: checkNull(userModel?.nickname),
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          Image.asset(
                            AssetImages.topCreator,
                            width: 38,
                            height: 35,
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      GestureDetector(
                        onTap: () async {
                          if (userModel == null) return;
                          final tag = TagUtil.generate();
                          await GoRoutes(
                            routeName: RouteName.followScreen,
                            arguments: {'userID': userModel?.sId, 'tag': tag},
                          ).toNamed();
                          accountCtl.update();
                        },
                        child: Container(
                          color: AppColors.transparent,
                          child: Wrap(
                            children: [
                              AppRichText(
                                leftTextModel: RichTextModel(
                                  label: '${LocaleKeys.followers.tr} ',
                                  fontSize: 11,
                                ),
                                rightTextModel: RichTextModel(
                                  label: '${userModel?.followers ?? 0}',
                                  fontSize: 12,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.displayMedium?.color,
                                  fontWeight: .w600,
                                ),
                              ),
                              SizedBox(
                                height: 20,
                                child: VerticalDivider(
                                  color: Theme.of(
                                    context,
                                  ).textTheme.displayMedium?.color,
                                  indent: 4,
                                  endIndent: 4,
                                ),
                              ),
                              AppRichText(
                                leftTextModel: RichTextModel(
                                  label: '${LocaleKeys.following.tr} ',
                                  fontSize: 11,
                                ),
                                rightTextModel: RichTextModel(
                                  label: '${userModel?.following ?? 0}',
                                  fontSize: 12,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.displayMedium?.color,
                                  fontWeight: .w600,
                                ),
                              ),
                              if (accountCtl.isContentCreator) ...[
                                SizedBox(
                                  height: 20,
                                  child: VerticalDivider(
                                    color: Theme.of(
                                      context,
                                    ).textTheme.displayMedium?.color,
                                    indent: 4,
                                    endIndent: 4,
                                  ),
                                ),
                                AppRichText(
                                  leftTextModel: RichTextModel(
                                    label: '${LocaleKeys.posts.tr} ',
                                    fontSize: 11,
                                  ),
                                  rightTextModel: RichTextModel(
                                    label: '${userModel?.postCount ?? 0}',
                                    fontSize: 12,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.displayMedium?.color,
                                    fontWeight: .w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (checkNull(userModel?.bio).isNotEmpty)
          Padding(
            padding: const .symmetric(vertical: 10, horizontal: 15),
            child: AppText(
              text: checkNull(UserService.instance.myUserModel?.bio),
              enableElipsis: false,
              fontSize: 13,
            ),
          ),
        if (checkNull(userModel?.bio).isEmpty) SizedBox(height: 5),
        RowRequestButton(accountCtl: accountCtl),
      ],
    );
  }
}

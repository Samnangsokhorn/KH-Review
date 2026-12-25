import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/account/views/widgets/bottom_sheet/switch_account_bottom_sheet.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/app/account/view_models/account_controller.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/features/user/views/widgets/profile_gradient_app_bar.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/others/custom_back_button.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class TopGradientAppBar extends ProfileGradientAppBar {
  final String tag;
  static UserModel? get userModel => UserService.instance.myUserModel;
  final bool isWithBack;
  final BuildContext context;

  TopGradientAppBar({
    super.key,
    this.isWithBack = false,
    required this.tag,
    required this.context,
  }) : super(
         leading: isWithBack ? CustomBackButton() : const SizedBox.shrink(),
         title: _switchButton(tag, context),
         actions: [
           IconButton(
             onPressed: () {},
             icon: SvgWidget(
               width: 25,
               height: 25,
               svg: AssetSVG.share1,
               color: Theme.of(context).appBarTheme.foregroundColor,
             ),
           ),
           IconButton(
             onPressed: () {
               GoRoutes(routeName: RouteName.settingScreen).toNamed();
             },
             icon: SvgWidget(
               svg: AssetSVG.setting,
               color: Theme.of(context).appBarTheme.foregroundColor,
             ),
           ),
         ],
       );

  static Widget _switchButton(String tag, BuildContext context) {
    final child = Row(
      mainAxisSize: .min,
      children: [
        GetBuilder<AccountController>(
          tag: tag,
          builder: (_) =>
              AppText(text: checkNull(userModel?.userName), fontWeight: .w600),
        ),
        SizedBox(width: 5),
        Container(
          padding: .all(3),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.3),
            shape: .circle,
            border: .all(width: 1, color: AppColors.white),
          ),
          child: SvgWidget(
            svg: AssetSVG.arrowDown,
            width: 10,
            height: 10,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
      ],
    );
    return Platform.isIOS
        ? CupertinoButton(
            onPressed: () {
              SwitchAccountBottomSheet().show();
            },
            padding: .zero,
            child: child,
          )
        : ElevatedButton(
            style: ButtonStyle(
              padding: .all(.zero),
              fixedSize: .all(.fromHeight(65)),
            ),
            onPressed: () {
              SwitchAccountBottomSheet().show();
            },
            child: child,
          );
  }
}

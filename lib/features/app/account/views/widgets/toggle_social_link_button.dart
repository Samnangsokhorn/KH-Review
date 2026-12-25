import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/utils/enum/enum_oauth.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/dialog/confirm_dialog.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ToggleSocialLinkButton extends StatelessWidget {
  const ToggleSocialLinkButton({
    super.key,
    required this.oAuth,
    this.isLinked = false,
    this.onLink,
    this.onUnLink,
  });

  final bool isLinked;
  final EnumOAuth oAuth;
  final void Function()? onLink;
  final void Function()? onUnLink;

  void _onTap() {
    if (!isLinked) {
      onLink?.call();
      return;
    }

    final myDialog = ConfirmDialog(
      description: oAuth.isGoogleSignIn
          ? LocaleKeys.descUnlinkGoogle
          : LocaleKeys.descUnlinkApple,
      labelCancel: LocaleKeys.cancel,
      labelOkay: LocaleKeys.unLink,
      onCancel: routeBack,
      onOkay: () {
        routeBack();
        Future.delayed(Duration(milliseconds: 300), () {
          onUnLink?.call();
        });
      },
    );
    myDialog.show();
  }

  @override
  Widget build(BuildContext context) {
    return RawMaterialButton(
      fillColor: isLinked ? AppColors.white : AppColors.blueDarker,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8),
        side: BorderSide(width: 1, color: AppColors.blueDarker),
      ),
      onPressed: _onTap,
      child: AppText(
        text: isLinked ? LocaleKeys.unLink : LocaleKeys.link,
        color: !isLinked ? AppColors.white : AppColors.blueDarker,
        fontSize: 12.5,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class OtpExceedDialog extends AppDialog {
  final VoidCallback? onOk;
  OtpExceedDialog({this.onOk})
    : super(
        builder: (context) => Column(
          mainAxisSize: .min,
          children: [
            const SizedBox(height: 10),
            Image.asset(AssetImages.otpExceed, width: 170, height: 170),
            const SizedBox(height: 20),
            AppText(
              text: LocaleKeys.exceedOTPRequestTitle,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              maxLine: 2,
              color: HexColor.fromHex('#250647'),
            ),
            const SizedBox(height: 5),
            AppText(
              text: LocaleKeys.exceedOTPRequestDesc,
              maxLine: 2,
              fontSize: 12,
              color: AppColors.whiteDarker,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: .infinity,
              child: AppButton(
                text: LocaleKeys.okay,
                radius: 15,
                backgroundColor: AppColors.blueDarker,
                onTap: () {
                  routeBack();
                  onOk?.call();
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      );
}

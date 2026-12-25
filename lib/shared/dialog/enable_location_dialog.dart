import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/shared/widgets/others/row_two_button.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class EnableLocationDialog extends AppDialog {
  final VoidCallback? onOK;
  EnableLocationDialog({this.onOK})
    : super(
        builder: (context) => Column(
          children: [
            const SizedBox(height: 20),
            Image.asset(AssetImages.requestLocation, height: 150),
            const SizedBox(height: 30),
            const AppText(
              text: 'ពុំទាន់បើកមុខងារទីតាំងក្នុងទូរស័ព្ទ',
              fontSize: 17,
              fontWeight: .w500,
            ),
            const SizedBox(height: 10),
            const AppText(
              text: 'ចូលទៅកាន់ការកំណត់ ហើយអនុញ្ញាតឱ្យបើកទីតាំង?',
              fontSize: 11,
              fontWeight: .w500,
              color: AppColors.whiteDarker,
              enableElipsis: false,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            RowTwoButton(
              leftButton: TwoButtonDetail(
                text: LocaleKeys.no,
                onTap: routeBack,
              ),
              rightButton: TwoButtonDetail(
                text: LocaleKeys.okay,
                onTap: () {
                  if (onOK != null) onOK();
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      );
}

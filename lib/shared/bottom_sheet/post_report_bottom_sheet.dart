import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

final _reportBlock = [
  LocaleKeys.blockThisContent,
  LocaleKeys.blockThisUser,
  LocaleKeys.spam,
  LocaleKeys.sexuallyExplicitViolent,
  LocaleKeys.abuseOrHarassment,
  LocaleKeys.falseInformation,
  LocaleKeys.other,
];

class MomentReportBottomSheet extends AppBottomSheet {
  MomentReportBottomSheet()
    : super(
        child: Column(
          mainAxisSize: .min,
          children: [
            ListView.separated(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(top: 10),
              shrinkWrap: true,
              itemBuilder: (context, index) => GestureDetector(
                onTap: routeBack,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  margin: EdgeInsets.symmetric(horizontal: 8),
                  child: AppText(
                    text: _reportBlock[index],
                    color: HexColor.fromHex('#072E59'),
                    fontSize: 12,
                  ),
                ),
              ),
              separatorBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Divider(
                  height: 0,
                  thickness: 1,
                  color: Color(0xFFF3F8FF),
                ),
              ),
              itemCount: _reportBlock.length,
            ),
            Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(horizontal: 10),
              child: AppButton(
                radius: 14,
                text: LocaleKeys.cancel,
                backgroundColor: AppColors.whiteF8,
                textColor: AppColors.black,
              ),
            ),
            SizedBox(height: 10),
          ],
        ),
      );
}

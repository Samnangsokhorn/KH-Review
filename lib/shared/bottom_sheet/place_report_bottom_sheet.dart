import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

final _reports = [
  LocaleKeys.permanentlyClosed,
  LocaleKeys.temporarilyClosed,
  LocaleKeys.wrongInfo,
  LocaleKeys.wrongLocation,
  LocaleKeys.duplicate,
  LocaleKeys.notARealBusiness,
  LocaleKeys.other,
];

class PlaceReportBottomSheet extends AppBottomSheet {
  PlaceReportBottomSheet()
    : super(
        child: Column(
          mainAxisSize: .min,
          children: [
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 10),
              shrinkWrap: true,
              itemBuilder: (context, index) => GestureDetector(
                onTap: () {
                  routeBack();
                  if (index == 6) _showOther();
                },
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: AppText(
                    text: _reports[index],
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
              itemCount: _reports.length,
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: AppButton(
                height: 50,
                onTap: routeBack,
                radius: 14,
                text: LocaleKeys.cancel,
                backgroundColor: AppColors.whiteF8,
                textColor: AppColors.black,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      );

  static void _showOther() {
    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: bottomSheetRadius),
      GestureDetector(
        onTap: dismissKeyboard,
        child: SafeArea(
          child: Padding(
            padding: const .symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                const Center(child: BottomSheetIndicator()),
                const SizedBox(height: 10),
                const AppText(
                  text: LocaleKeys.whyDoYouWantToReportThisPlace,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                const SizedBox(height: 5),
                AppText(
                  text: LocaleKeys.reportPlaceDescription,
                  fontSize: 12,
                  color: AppColors.whiteDarker,
                  enableElipsis: false,
                ),
                const SizedBox(height: 5),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: TextField(
                    maxLines: 7,
                    decoration: InputDecoration(
                      hintText: '${LocaleKeys.report}...',
                      contentPadding: EdgeInsets.all(10),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    onTap: routeBack,
                    height: 50,
                    text: LocaleKeys.submitReport,
                    backgroundColor: HexColor.fromHex('#E56868'),
                  ),
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

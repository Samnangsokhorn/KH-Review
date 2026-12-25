import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ReviewReportDialog extends AppDialog {
  ReviewReportDialog()
    : super(
        padding: const .symmetric(horizontal: 10, vertical: 15),
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      SizedBox(width: 10),
                      SvgWidget(svg: AssetSVG.warning),
                      SizedBox(width: 10),
                      Flexible(
                        child: AppText(
                          text: LocaleKeys.reportThisReview,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 10),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: routeBack,
                  child: SvgWidget(
                    svg: AssetSVG.cancel,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _reportCard(LocaleKeys.spam),
            _reportCard(LocaleKeys.sexuallyExplicitViolent),
            _reportCard(LocaleKeys.abuseOrHarassment),
            _reportCard(LocaleKeys.falseInformation),
          ],
        ),
      );

  static Widget _reportCard(String title) {
    return GestureDetector(
      onTap: routeBack,
      child: Container(
        color: AppColors.transparent,
        padding: EdgeInsets.symmetric(
          vertical: getResponsive(8),
          horizontal: 15,
        ),
        alignment: Alignment.centerLeft,
        child: AppText(text: title, color: AppColors.whiteDarker),
      ),
    );
  }
}

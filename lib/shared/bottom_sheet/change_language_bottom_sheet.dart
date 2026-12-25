import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ChangeLanguageBottomSheet extends AppBottomSheet {
  ChangeLanguageBottomSheet()
    : super(
        child: Flexible(
          child: Column(
            mainAxisSize: .min,
            children: [
              AppButton(
                height: 55,
                backgroundColor: AppColors.transparent,
                onTap: () {
                  routeBack();
                  AppTranslationController.find.changeLanguage(.kh);
                },
                child: Row(
                  mainAxisAlignment: .center,
                  children: const [
                    SvgWidget(svg: AssetSVG.khmerFlag),
                    SizedBox(width: 10),
                    AppText(text: LocaleKeys.khmer),
                  ],
                ),
              ),
              Divider(height: 0),
              AppButton(
                height: 55,
                backgroundColor: AppColors.transparent,
                onTap: () {
                  routeBack();
                  AppTranslationController.find.changeLanguage(.english);
                },
                child: Row(
                  mainAxisAlignment: .center,
                  children: const [
                    SvgWidget(svg: AssetSVG.englandFlag),
                    SizedBox(width: 10),
                    AppText(text: LocaleKeys.english),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class LanguageDialog {
  static void show() {
    Get.dialog(
      useSafeArea: false,
      barrierDismissible: false,
      barrierColor: AppColors.transparent,
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          color: HexColor.fromHex('#17519C').withValues(alpha: 0.54),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppText(
                text: 'សូមជ្រើសរើសភាសា',
                color: AppColors.white,
                fontWeight: .w600,
                fontSize: 18,
              ),
              const SizedBox(height: 5),
              AppText(
                text: 'Please select a language ',
                color: AppColors.white.withValues(alpha: 0.8),
                fontSize: 13,
              ),
              const SizedBox(height: 15),

              _buildLanguageButton(
                AssetSVG.khmerFlag,
                LocaleKeys.khmer,
                () => AppTranslationController.find.changeLanguage(.kh),
              ),
              _buildLanguageButton(
                AssetSVG.englandFlag,
                LocaleKeys.english,
                () => AppTranslationController.find.changeLanguage(.english),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildLanguageButton(String flag, String title, Function() onTap) =>
    GestureDetector(
      onTap: () {
        routeBack();
        onTap();
      },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 325),
        margin: const EdgeInsets.only(top: 15),
        decoration: BoxDecoration(
          color: HexColor.fromHex('#9BB3D3').withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(43),
          border: Border.all(
            width: 0.8,
            color: AppColors.white.withValues(alpha: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgWidget(svg: flag),
              const SizedBox(width: 8),
              AppText(text: title, color: AppColors.white),
            ],
          ),
        ),
      ),
    );

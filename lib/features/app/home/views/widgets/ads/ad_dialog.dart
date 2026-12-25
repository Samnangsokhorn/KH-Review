import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/enum_advertisment.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/shared/widgets/others/count_down_widget.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AdDialog {
  final String? title;
  final String? description;
  final String imageUrl;
  final String? actionText;
  final VoidCallback? onActionPressed;
  final EnumAds adType;

  AdDialog({
    required this.imageUrl,
    this.title,
    this.description,
    this.actionText,
    this.onActionPressed,
    this.adType = EnumAds.fullImage,
  });

  void show() {
    switch (adType) {
      case .image:
        _imageAdDialog();
        break;
      case .fullImage:
        _fullImageAdDialog();
        break;
      case .fullDetail:
        _fullDetailAdDialog();
        break;
    }
  }

  void _imageAdDialog() {
    Get.dialog(
      useSafeArea: false,
      barrierColor: AppColors.transparent,
      Material(
        color: AppColors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: Container(color: AppColors.black.withValues(alpha: 0.6)),
              ),
            ),
            // ConstrainedBox(
            //   constraints: BoxConstraints(
            //     maxWidth: (AppSize.appWidth * 0.45) / (3 / 4),
            //   ),
            //   child: CustomCachedImage(image: imageUrl, radius: 12),
            // ),
            Image.asset(imageUrl, width: AppSize.appWidth * 0.65, fit: .cover),
            Positioned(
              bottom: AppSize.sb + 25,
              child: SafeArea(
                child: GestureDetector(
                  onTap: routeBack,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                    child: SvgWidget(svg: AssetSVG.cancel),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _fullDetailAdDialog() {
    Get.dialog(
      useSafeArea: false,
      barrierColor: AppColors.transparent,
      Material(
        color: AppColors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                child: Container(color: AppColors.black.withValues(alpha: 0.6)),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 500),
              child: AppCard(
                margin: const .symmetric(horizontal: 30),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Padding(
                      padding: const .all(2.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                          bottom: Radius.circular(10),
                        ),
                        child: Image.asset(
                          imageUrl,
                          width: double.infinity,
                          height: AppSize.appHeight * 0.45,
                        ),
                        // child: CustomCachedImage(
                        //   image: imageUrl,
                        //   width: double.infinity,
                        //   height: AppSize.appHeight * 0.45,
                        // ),
                      ),
                    ),
                    Padding(
                      padding: const .symmetric(vertical: 10, horizontal: 13),
                      child: Column(
                        children: [
                          AppText(
                            text:
                                'ក្រុមអ្នកសង្កេតការណ៍អន្តរកាល (IOT) អញ្ជើញធ្វើដំណើរចាកចេញពីរាជធានីភ្នំពេញ ដើម្បីចុះសង្កេតការណ៍ស្ថានភាពនៅតាមបណ្តោយព្រំដែន កម្ពុជា-ថៃ',
                            fontWeight: FontWeight.w600,
                            maxLine: 2,
                            fontSize: 18,
                          ),
                          SizedBox(height: 10),
                          AppText(
                            text:
                                'ក្រុមអ្នកសង្កេតការណ៍អន្តរកាល (IOT) អញ្ជើញធ្វើដំណើរចាកចេញពីរាជធានីភ្នំពេញ ដើម្បីចុះសង្កេតការណ៍ស្ថានភាពនៅតាមបណ្តោយព្រំដែន កម្ពុជា-ថៃ',
                            maxLine: 2,
                            color: AppColors.whiteDarker,
                          ),
                          SizedBox(height: 20),

                          Container(
                            height: 55,
                            margin: EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              border: Border.all(
                                width: 5,
                                color: HexColor.fromHex('#F3F8FF'),
                              ),
                              borderRadius: BorderRadius.circular(30),
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                stops: const [0.5, 0.65, 0.8, 1],
                                colors: [
                                  HexColor.fromHex('#006BE4'),
                                  HexColor.fromHex('#028FFD'),
                                  HexColor.fromHex('#0FC1DE'),
                                  HexColor.fromHex('#84E3D5'),
                                ],
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppText(
                                  text: LocaleKeys.moreInfo,
                                  color: AppColors.white,
                                  fontSize: 13,
                                ),
                                SizedBox(width: 5),
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: AppColors.white.withValues(
                                    alpha: 0.24,
                                  ),
                                  child: SvgWidget(
                                    svg: AssetSVG.arrowForward,
                                    color: AppColors.white,
                                    width: 15,
                                    height: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: AppSize.sb + 25,
              child: SafeArea(
                child: GestureDetector(
                  onTap: routeBack,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                    child: SvgWidget(svg: AssetSVG.cancel),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _fullImageAdDialog() {
    Get.dialog(
      useSafeArea: false,
      barrierColor: AppColors.black.withValues(alpha: 0.6),
      Material(
        color: AppColors.transparent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // CustomCachedImage(image: imageUrl),
            Image.asset(imageUrl),
            Positioned(
              right: 10,
              top: 10,
              child: SafeArea(
                child: GestureDetector(
                  onTap: routeBack,
                  child: CountDownWidget(
                    onExpired: routeBack,
                    builder: (duration) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: AppText(
                        text: '${LocaleKeys.skip} (${duration.inSeconds}s)',
                        color: AppColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button_1.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/shared/widgets/card/claim_place_card.dart';

class ClaimRequestApprovalDialog {
  static void show() {
    final listPlace = Get.find<HomeController>(
      tag: appSessionTag,
    ).listRecommendPlaces.take(2);
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      barrierColor: AppColors.transparent,
      useSafeArea: false,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          color: AppColors.black.withValues(alpha: 0.65),
          child: Center(
            child: Container(
              margin: const .all(20),
              padding: const .all(20),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).bottomNavigationBarTheme.backgroundColor,
                borderRadius: .circular(22),
              ),
              child: Column(
                mainAxisSize: .min,
                mainAxisAlignment: .center,
                children: [
                  Image.asset(AssetImages.claimRequestApproval, width: 200),
                  const AppText(
                    text: 'Business Claim Approved!',
                    fontWeight: .w600,
                    fontSize: 16,
                  ),
                  const Gap(10),
                  AppText(
                    text:
                        'Congratulations! Your claim has been approved. You can now manage your business place on KH-Review.',
                    fontSize: 11,
                    enableElipsis: false,
                    color: Theme.of(
                      context,
                    ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
                  ),
                  const Gap(10),
                  ...listPlace.map(
                    (placeModel) => Padding(
                      padding: const .only(top: 10),
                      child: ClaimPlaceCard(placeModel: placeModel),
                    ),
                  ),
                  const Gap(20),
                  SizedBox(
                    width: .infinity,
                    child: AppGradientButton1(
                      text: LocaleKeys.manageYourBusinessPlace,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  const Gap(10),
                  SizedBox(
                    width: .infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: AppText(
                        text: LocaleKeys.close,
                        fontSize: 12.5,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

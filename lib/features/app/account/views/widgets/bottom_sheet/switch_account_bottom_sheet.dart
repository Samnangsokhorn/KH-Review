import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/features/_/business_screen.dart';
import 'package:travel_project/features/app/account/views/widgets/dialog/switch_account_loading.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/shared/widgets/card/claim_place_card.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

class SwitchAccountBottomSheet extends AppBottomSheet {
  SwitchAccountBottomSheet() : super(child: _Child());
}

class _Child extends StatelessWidget {
  static final myInfo = UserService.instance.myUserModel;
  static final listPlace = Get.find<HomeController>(
    tag: appSessionTag,
  ).listRecommendPlaces.take(2);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(15),
      margin: .only(top: 15),
      decoration: BoxDecoration(
        borderRadius: .circular(17),
        border: .all(color: AppColors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              SwitchAccountLoading.show();
              Future.delayed(Duration(seconds: 3), () {}).then((_) {
                SwitchAccountLoading.hide();
                AuthenticationService.instance.refreshAppSession();
              });
            },
            child: Container(
              color: AppColors.transparent,
              child: Row(
                children: [
                  AppSquircleClipper(
                    child: CustomCachedImage(
                      image: checkNull(myInfo?.profilePicture),
                      width: 45,
                      height: 45,
                    ),
                  ),
                  Gap(10),
                  Expanded(
                    child: AppText(
                      text: checkNull(myInfo?.userName),
                      fontWeight: .w500,
                    ),
                  ),
                  _toggleCheck(true),
                ],
              ),
            ),
          ),
          Divider(
            color: AppColors.black.withValues(alpha: 0.04),
            thickness: 1,
            height: 30,
          ),
          for (var p in listPlace.indexed)
            Padding(
              padding: .only(top: p.$1 == 0 ? 0 : 10),
              child: ClaimPlaceCard(
                placeModel: p.$2,
                onTap: () {
                  SwitchAccountLoading.show();
                  Future.delayed(Duration(seconds: 3), () {}).then((_) {
                    SwitchAccountLoading.hide();
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => BusinessScreen()),
                      );
                    }
                  });
                },
                backgroundColor: AppColors.transparent,
                border: .all(color: AppColors.black.withValues(alpha: 0.06)),
                action: Padding(
                  padding: const .only(right: 10),
                  child: _toggleCheck(false),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _toggleCheck(bool isChecked) => isChecked
      ? SvgWidget(svg: AssetSVG.checked, width: 25, height: 25)
      : Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: .circle,
            border: isChecked
                ? null
                : .all(color: AppColors.black.withValues(alpha: 0.08)),
          ),
        );
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class RemoveFollowBottomSheet extends AppBottomSheet {
  final UserModel userModel;
  final VoidCallback? onRemoveFollow;
  RemoveFollowBottomSheet({required this.userModel, this.onRemoveFollow})
    : super(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10),
            ListTile(
              leading: CustomCachedImage(
                width: 50,
                height: 50,
                image: checkNull(userModel.profilePicture),
                radius: 100,
              ),
              title: AppText(
                text: LocaleKeys.removeFollow,
                enableResponsive: false,
                fontWeight: .w600,
                fontSize: 16,
              ),
              subtitle: AppText(
                text: '${LocaleKeys.removeFollowDesc.tr} ',
                enableResponsive: false,
                fontSize: 13,
                color: HexColor.fromHex('#8192A7'),
              ),
            ),
            Divider(),
            GestureDetector(
              onTap: () {
                onRemoveFollow?.call();
              },
              child: Container(
                width: .infinity,
                color: AppColors.transparent,
                height: 50,
                alignment: .center,
                child: AppText(
                  text: LocaleKeys.remove,
                  color: AppColors.red,
                  fontWeight: .w600,
                ),
              ),
            ),
          ],
        ),
      );
}

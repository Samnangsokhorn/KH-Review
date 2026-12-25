import 'package:flutter/material.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/shared/widgets/image/squircle_profile_photo.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class UnfollowBottomSheet extends AppBottomSheet {
  final UserModel userModel;
  UnfollowBottomSheet({required this.userModel})
    : super(
        child: Column(
          mainAxisSize: .min,
          children: [
            SizedBox(height: 10),
            ListTile(
              leading: SquircleProfilePhoto(
                userModel: userModel,
                width: 50,
                height: 50,
                padding: .all(3),
              ),
              title: AppText(
                text: 'Unfollow ?',
                enableResponsive: false,
                fontWeight: .w600,
                fontSize: 16,
              ),
              subtitle: AppText(
                text: 'Are you sure you want to unfollow this user.',
                enableResponsive: false,
                fontSize: 13,
                color: HexColor.fromHex('#8192A7'),
              ),
            ),
            Divider(),
            GestureDetector(
              onTap: () {
                routeBack(result: true);
              },
              child: Container(
                width: .infinity,
                color: AppColors.transparent,
                height: 50,
                alignment: .center,
                child: AppText(
                  text: 'Unfollow',
                  color: AppColors.red,
                  fontWeight: .w600,
                ),
              ),
            ),
          ],
        ),
      );
}

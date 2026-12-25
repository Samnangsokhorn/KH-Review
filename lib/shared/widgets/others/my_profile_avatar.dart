import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badge;
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/squircle_profile_photo.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

class MyProfileAvatar extends StatelessWidget {
  const MyProfileAvatar({
    super.key,
    this.child,
    this.onTap,
    this.isWithUpdatingState = false,
    this.isOutlinedCamera = true,
    this.height,
    this.width,
  });

  final Widget? child;
  final void Function()? onTap;
  final bool isWithUpdatingState;
  final bool isOutlinedCamera;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: badge.Badge(
        onTap: onTap,
        badgeStyle: badge.BadgeStyle(badgeColor: AppColors.white),
        badgeAnimation: badge.BadgeAnimation.slide(
          curve: Curves.easeOut,
          animationDuration: Duration(milliseconds: 300),
          slideTransitionPositionTween: badge.SlideTween(
            begin: Offset(0, 0.5),
            end: Offset(0, 0),
          ),
        ),
        badgeContent: CircleAvatar(
          radius: getResponsive(8),
          backgroundColor: AppColors.whiteF1,
          child: SvgWidget(
            svg: isOutlinedCamera ? AssetSVG.cameraOutlined : AssetSVG.camera,
          ),
        ),
        position: badge.BadgePosition.bottomEnd(bottom: 5, end: 5),
        child: Container(
          width: width,
          height: height,
          margin: .only(right: 18),
          child: isWithUpdatingState
              ? child ?? const SizedBox()
              : SquircleProfilePhoto(
                  width: width,
                  height: height,
                  userModel: UserService.instance.myUserModel ?? UserModel(),
                  fontWeight: .w500,
                  onTap: onTap,
                ),
        ),
      ),
    );
  }
}

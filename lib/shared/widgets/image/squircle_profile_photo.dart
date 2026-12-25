import 'package:flutter/material.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SquircleProfilePhoto extends StatelessWidget {
  const SquircleProfilePhoto({
    super.key,
    required this.userModel,
    this.padding,
    this.fontSizeNoImage,
    this.fontWeight,
    this.height,
    this.width,
    this.onTap,
    this.borderWidth = 0,
    this.borderColor,
  });

  final UserModel userModel;
  final EdgeInsets? padding;
  final double? fontSizeNoImage;
  final FontWeight? fontWeight;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final double? borderWidth;
  final Color? borderColor;

  String get profile => checkNull(userModel.profilePicture);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap?.call();
      },
      child: AppSquircleClipper(
        borderColor: borderColor,
        borderWidth: borderWidth,
        child: profile.isNotEmpty
            ? CustomCachedImage(
                image: profile,
                fit: BoxFit.cover,
                width: width,
                height: height,
              )
            : Container(
                padding: padding,
                width: width,
                height: height,
                decoration: BoxDecoration(gradient: GradientColors.blue()),
                child: FittedBox(
                  child: AppText(
                    text: _emptyProfileStr(),
                    color: AppColors.white,
                    fontSize: fontSizeNoImage,
                    fontWeight: fontWeight,
                  ),
                ),
              ),
      ),
    );
  }

  String _emptyProfileStr() {
    final v = userModel.userName?[0] ?? '';
    if (v.isEmpty) return '';

    List<String> words = v.split(' ');
    String result = '';

    for (var word in words) {
      result += word[0];
    }

    return result.toUpperCase();
  }
}

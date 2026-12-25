import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel_project/features/media_viewer/media_viewer_screen.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/image_util.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ImagePickerBottomSheet extends AppBottomSheet {
  final void Function(XFile v)? onSelected;
  final Color? bgColor;
  final BuildContext context;

  static String get profilePhoto =>
      checkNull(UserService.instance.myUserModel?.profilePicture);

  ImagePickerBottomSheet(this.context, {this.onSelected, this.bgColor})
    : super(
        child: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            if (profilePhoto.isNotEmpty) ...[
              _pickOptionWidget(
                bgColor: bgColor,
                onTap: () {
                  goToMediaViewer(
                    context,
                    listMedia: [
                      MediaPreviewModel(url: checkNull(profilePhoto)),
                    ],
                  );
                },
                AssetSVG.pickGallery,
                LocaleKeys.viewProfilePicture,
              ),
              Padding(
                padding: const .symmetric(horizontal: 30),
                child: Divider(height: 0, thickness: 1),
              ),
            ],
            _pickOptionWidget(
              bgColor: bgColor,
              onTap: () => ImageUtil.pickImage(.camera).then((value) {
                routeBack();
                if (value != null) {
                  onSelected?.call(value);
                }
              }),
              AssetSVG.pickCamera,
              LocaleKeys.takeAPicture,
            ),
            Padding(
              padding: const .symmetric(horizontal: 20),
              child: Divider(height: 0, thickness: 1),
            ),
            _pickOptionWidget(
              bgColor: bgColor,
              onTap: () => ImageUtil.pickImage(.gallery).then((value) {
                routeBack();
                if (value != null) {
                  onSelected?.call(value);
                }
              }),
              AssetSVG.pickGallery,
              LocaleKeys.chooseAPhotoFromGallery,
            ),

            SizedBox(height: 10),
          ],
        ),
      );
  static Widget _pickOptionWidget(
    String icon,
    String title, {
    Function()? onTap,
    Color? bgColor,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: .infinity,
      alignment: .centerLeft,
      padding: .all(15),
      decoration: BoxDecoration(
        color: bgColor ?? AppColors.white,
        borderRadius: .circular(45),
      ),
      child: Row(
        mainAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          SvgWidget(svg: icon),
          SizedBox(width: 10),
          AppText(
            text: title,
            fontSize: 15,
            fontWeight: .w500,
            enableResponsive: false,
          ),
        ],
      ),
    ),
  );
}

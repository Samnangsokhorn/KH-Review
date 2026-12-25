import 'dart:io';
import 'package:custom_image_crop/custom_image_crop.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

class CustomImageCropperWidget extends StatelessWidget {
  const CustomImageCropperWidget({
    super.key,
    required this.imageFile,
    required this.customImageCropController,
  });
  final XFile imageFile;
  final CustomImageCropController customImageCropController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: _buildBody,
      bottomNavigationBar: _buildSaveButton,
    );
  }

  Widget get _buildBody => SafeArea(
    child: Stack(
      children: [
        CustomImageCrop(
          backgroundColor: AppColors.transparent,
          cropController: customImageCropController,
          image: FileImage(File(imageFile.path)),
          shape: .Ratio,
          ratio: Ratio(width: AppSize.appWidth, height: AppSize.appWidth),
          customProgressIndicator: const CupertinoActivityIndicator(),
          imageFit: CustomImageFit.fillVisibleWidth,
          pathPaint: Paint()
            ..color = AppColors.white
            ..strokeWidth = 1.0
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round,
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => routeBack(),
            child: CircleAvatar(
              backgroundColor: AppColors.white.withValues(alpha: 0.1),
              child: SvgWidget(svg: AssetSVG.cancel),
            ),
          ),
        ),
      ],
    ),
  );

  Widget get _buildSaveButton => DecoratedBox(
    decoration: BoxDecoration(color: AppColors.black),
    child: SafeArea(
      child: Padding(
        padding: const .all(8.0),
        child: AppButton(
          onTap: () async {
            final croppedImage = await customImageCropController.onCropImage();
            routeBack(result: croppedImage);
          },
          text: LocaleKeys.save,
          backgroundColor: AppColors.white,
          textColor: AppColors.black,
          overlayColor: AppColors.blueDarker.withValues(alpha: 0.03),
        ),
      ),
    ),
  );
}

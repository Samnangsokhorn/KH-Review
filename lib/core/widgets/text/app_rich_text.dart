import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class RichTextModel {
  final String label;
  bool enableResponsive;
  Color? color;
  double? fontSize;
  FontWeight? fontWeight;

  RichTextModel({
    required this.label,
    this.enableResponsive = true,
    this.color,
    this.fontSize,
    this.fontWeight,
  });
}

class AppRichText extends StatelessWidget {
  const AppRichText({
    super.key,
    required this.leftTextModel,
    required this.rightTextModel,
    this.textAlign = .center,
    this.maxLines,
    this.textOverflow = .clip,
  });

  final RichTextModel leftTextModel;
  final RichTextModel rightTextModel;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow textOverflow;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: textAlign,
      textScaler: .noScaling,
      maxLines: maxLines,
      overflow: textOverflow,
      text: TextSpan(
        text: leftTextModel.label.tr,
        style: AppTextStyle(
          color: leftTextModel.color ?? AppColors.whiteDarker,
          fontWeight: leftTextModel.fontWeight ?? .w400,
          fontSize: leftTextModel.enableResponsive
              ? getResponsive(leftTextModel.fontSize ?? 14)
              : leftTextModel.fontSize,
        ),
        children: [
          TextSpan(
            text: rightTextModel.label.tr,
            style: AppTextStyle(
              color: rightTextModel.color ?? AppColors.blueDarker,
              fontWeight: rightTextModel.fontWeight ?? .w500,
              fontSize: rightTextModel.enableResponsive
                  ? getResponsive(rightTextModel.fontSize ?? 14)
                  : rightTextModel.fontSize,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class RemovePlaceFromSaveBottomSheet extends AppBottomSheet {
  final VoidCallback? onRemove;
  RemovePlaceFromSaveBottomSheet({this.onRemove})
    : super(
        child: GestureDetector(
          onTap: onRemove,
          child: Container(
            padding: .symmetric(vertical: 12, horizontal: 20),
            color: AppColors.transparent,
            child: Row(
              children: [
                SvgWidget(
                  svg: AssetSVG.unsave,
                  color: Get.theme.textTheme.displayMedium?.color,
                ),
                Gap(10),
                AppText(
                  text: 'Remove from save',
                  fontWeight: .w500,
                  fontSize: 13,
                ),
              ],
            ),
          ),
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class RowTickIconAttractionWidget extends StatelessWidget {
  const RowTickIconAttractionWidget({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: .circular(7),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          SvgWidget(
            svg: AssetSVG.checkCircleOutlined,
            width: getResponsive(12),
            height: getResponsive(12),
            color: AppColors.blue,
          ),
          const Gap(5),
          AppText(text: label, fontSize: 12, color: AppColors.black),
        ],
      ),
    );
  }
}

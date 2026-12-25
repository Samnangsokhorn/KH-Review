import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class BackTextFieldWidget extends StatelessWidget {
  const BackTextFieldWidget({
    super.key,
    required this.controller,
    this.onSubmitted,
    this.onChanged,
  });

  final TextEditingController controller;
  final void Function(String)? onSubmitted;
  final void Function(String)? onChanged;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(top: 8),
      child: Row(
        children: [
          BackButton(
            onPressed: () {
              dismissKeyboard();
              routeBack();
            },
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(51),
              child: TextField(
                controller: controller,
                autofocus: true,
                cursorColor: defaultCusorColor,
                onChanged: (value) {
                  if (onChanged != null) onChanged!(value);
                },
                onSubmitted: (value) {
                  if (onSubmitted != null) onSubmitted!(value);
                },
                style: AppTextStyle(fontSize: 17),
                decoration: InputDecoration(
                  contentPadding: .symmetric(horizontal: 15, vertical: 13),
                  border: InputBorder.none,
                  hintText: LocaleKeys.searchPlace.tr,
                  // suffixIcon: Padding(
                  //   padding: const EdgeInsets.all(12.0),
                  //   child: SvgWidget(svg: AssetSVG.search),
                  // ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: .circular(51),
                    borderSide: BorderSide(width: 1, color: AppColors.whiteF1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: .circular(51),
                    borderSide: BorderSide(width: 1, color: AppColors.whiteF1),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 46,
            height: 46,
            padding: .all(12),
            margin: .symmetric(horizontal: 10),
            decoration: BoxDecoration(
              shape: .circle,
              gradient: GradientColors.blue(),
            ),
            child: SvgWidget(svg: AssetSVG.search, color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

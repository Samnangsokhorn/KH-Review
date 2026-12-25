import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/province/models/province_model.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/shared/bottom_sheet/not_extended/province_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class TextFieldWithProvinceFilter extends StatelessWidget {
  const TextFieldWithProvinceFilter({
    super.key,
    this.isWithFilter = false,
    this.onTap,
    this.provinceModel,
    this.onSelectedProvince,
  });

  final bool isWithFilter;
  final VoidCallback? onTap;
  final ProvinceModel? provinceModel;
  final void Function(ProvinceModel province)? onSelectedProvince;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.only(left: 18, right: 8),
        prefixIcon: isWithFilter ? _buildProvinceFilter(context) : null,
        suffixIcon: _buildSearchIcon(),
        hintText: LocaleKeys.searchPlace.tr,
        hintStyle: AppTextStyle(fontSize: 16, color: AppColors.whiteDarker),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: AppColors.borderColor),
          borderRadius: .circular(65),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(width: 1, color: AppColors.borderColor),
          borderRadius: .circular(65),
        ),
      ),
    );
  }

  Widget _buildProvinceFilter(BuildContext context) => GestureDetector(
    onTap: () {
      ProvinceBottomSheet.show(
        provinceModel: provinceModel,
        onSelected: (province) {
          onSelectedProvince?.call(province);
        },
      );
    },
    child: Container(
      constraints: BoxConstraints(maxWidth: 150),
      margin: .symmetric(horizontal: 6, vertical: 4),
      padding: .all(6),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.1),
        borderRadius: .circular(65),
        border: Theme.brightnessOf(context) == .dark
            ? .all(color: AppColors.blue.withValues(alpha: 0.1))
            : null,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(Icons.location_on, color: AppColors.blue, size: 20),
          Flexible(
            child: Padding(
              padding: .symmetric(horizontal: 5),
              child: AppText(
                text: AppTranslationController.find.isENG
                    ? checkNull(provinceModel?.provinceEn)
                    : checkNull(provinceModel?.provinceKh),
                enableResponsive: false,
                fontSize: 16,
              ),
            ),
          ),
          SvgWidget(
            svg: AssetSVG.arrowDown,
            color: Theme.of(context).iconTheme.color,
          ),
        ],
      ),
    ),
  );

  Widget _buildSearchIcon() => Container(
    width: 65,
    margin: .symmetric(horizontal: 6, vertical: 4),
    padding: .all(6),
    decoration: BoxDecoration(
      gradient: GradientColors.blue(),
      borderRadius: .circular(65),
    ),
    child: Icon(CupertinoIcons.search, color: AppColors.white),
  );
}

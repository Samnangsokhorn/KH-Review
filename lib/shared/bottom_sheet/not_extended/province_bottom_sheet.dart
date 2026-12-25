import 'package:flutter/material.dart';
import 'package:travel_project/features/province/models/province_model.dart';
import 'package:travel_project/features/province/view_models/province_controller.dart';
import 'package:travel_project/features/province/views/widgets/list_province_card.dart';
import 'package:travel_project/features/province/views/widgets/province_textfield.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ProvinceBottomSheet {
  static void show({
    ProvinceModel? provinceModel,
    required void Function(ProvinceModel province)? onSelected,
  }) {
    if (!Get.isRegistered<ProvinceController>()) {
      Get.put(ProvinceController(provinceModel: provinceModel));
    }
    Get.bottomSheet(
      backgroundColor: Get.theme.bottomSheetTheme.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: bottomSheetRadius),
      SafeArea(
        child: GetBuilder<ProvinceController>(
          builder: (con) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(width: 30),
                      AppText(
                        text: checkNull(con.selectedProvince?.provinceKh),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      GestureDetector(
                        onTap: () {
                          if (Get.isBottomSheetOpen ?? false) {
                            routeBack();
                          }
                        },
                        child: SvgWidget(
                          svg: AssetSVG.cancel,
                          color: Get.textTheme.displayMedium?.color,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  ProvinceTextField(
                    controller: con.provinceController,
                    onChanged: (text) => con.debounceRefreshProvinces(),
                  ),
                  SizedBox(height: 10),
                  Expanded(
                    child: ListProvinceCard(
                      scrollPhysics: AlwaysScrollableScrollPhysics(),
                      listProvince: con.listProvinces,
                      isLoading: con.isLoading,
                      onTap: (province) {
                        onSelected?.call(province);
                        con.selectProvince(province);
                        if (Get.isBottomSheetOpen ?? false) {
                          routeBack();
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ).whenComplete(() {
      Get.delete<ProvinceController>();
    });
  }
}

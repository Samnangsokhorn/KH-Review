import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/account/view_models/account_controller.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/user/views/widgets/tab_view/moment/moment_tab_view.dart';
import 'package:travel_project/features/user/views/widgets/tab_view/saved_place/saved_place_tab_view.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/shared/widgets/tab/tab_rounded_indicator_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class SavedTabView extends StatelessWidget {
  const SavedTabView({super.key, required this.tag, required this.controller});

  final String tag;
  final AccountController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        const SizedBox(height: kToolbarHeight),
        Container(
          height: 40,
          padding: const .symmetric(horizontal: 10),
          child: Obx(() {
            return TabRoundedIndicatorWidget(
              tabController: controller.saveTabController,
              color: AppColors.blueDarker,
              children: [
                Tab(
                  child: _buildSaveTab(
                    label: LocaleKeys.places,
                    count: '${controller.totalSavePlaceCount.value}',
                    isSelected: controller.currentSaveIdx.value == 0,
                  ),
                ),
                Tab(
                  child: _buildSaveTab(
                    label: LocaleKeys.moments,
                    count: '${controller.totalSaveMomentCount.value}',
                    isSelected: controller.currentSaveIdx.value == 1,
                  ),
                ),
              ],
            );
          }),
        ),
        Expanded(
          child: TabBarView(
            controller: controller.saveTabController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              SavedPlaceTabView(
                isWithSliverOverlapInjector: false,
                storageKey: 'account-save-place-key',
                tag: tag,
                userID: checkNull(controller.userModel?.sId),
                onLoaded: (totalPlaceCount) {
                  controller.setTotalSavePlaceCount = totalPlaceCount;
                },
              ),
              MomentTabView(
                isWithSliverOverlapInjector: false,
                tag: tag,
                tab: 'save',
                userModel: controller.userModel ?? UserModel(),
                isWithDesc: false,
                storageKey: 'account-save-moment-key',
                emptyWidget: _emptyWidget(
                  icon: AssetSVG.save,
                  label: LocaleKeys.thereAreNotYetAnySave,
                ),
                onLoaded: (totalMomentCount) {
                  controller.setTotalSaveMomentCount = totalMomentCount;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSaveTab({
    required String label,
    String? count,
    bool isSelected = false,
  }) {
    return Row(
      mainAxisSize: .min,
      children: [
        AppText(
          text: label,
          enableResponsive: false,
          fontSize: 15.5,
          color: isSelected
              ? AppColors.blueDarker
              : HexColor.fromHex('#94AAC2'),
          fontWeight: .w600,
        ),
        const SizedBox(width: 10),
        Container(
          padding: const .symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.blueDarker
                : HexColor.fromHex('#94AAC2'),
            borderRadius: .circular(13),
          ),
          child: AppText(
            text: checkNull(count),
            color: AppColors.white,
            enableResponsive: false,
          ),
        ),
      ],
    );
  }

  Widget _emptyWidget({required String icon, required String label}) => Column(
    children: [
      const SizedBox(height: 90),
      SvgWidget(
        svg: icon,
        width: 30,
        height: 30,
        color: HexColor.fromHex('#94AAC2'),
      ),
      const SizedBox(height: 10),
      AppText(text: label, color: AppColors.whiteDarker, fontSize: 12.5),
    ],
  );
}

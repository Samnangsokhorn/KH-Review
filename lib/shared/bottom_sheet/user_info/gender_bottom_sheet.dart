import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/utils/enum/enum_gender.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class GenderBottomSheet extends AppBottomSheet {
  final void Function(EnumGender gender)? onSelectedGender;

  GenderBottomSheet({this.onSelectedGender})
    : super(
        onShow: () {
          Get.put(_GenderCtl());
        },
        child: Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                const SizedBox(height: 15),
                const Padding(
                  padding: .symmetric(horizontal: 8),
                  child: Column(
                    spacing: 10,
                    crossAxisAlignment: .start,
                    children: [
                      AppText(
                        text: LocaleKeys.gender,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        maxLine: 3,
                      ),
                      AppText(
                        text: LocaleKeys.genderDesc,
                        fontSize: 11,
                        enableElipsis: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GetBuilder<_GenderCtl>(
                  builder: (ctl) {
                    return ListView.separated(
                      itemCount: genders.length,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return _MyToggleButton(
                          bgColor: Theme.of(
                            context,
                          ).bottomSheetTheme.backgroundColor,
                          onTap: () => ctl.selectGender(genders[index]),
                          isSelected: ctl.selectedGender == genders[index],
                          child: AppText(
                            text: genders[index].label,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                      separatorBuilder: (context, index) => Padding(
                        padding: const .symmetric(horizontal: 10),
                        child: Divider(
                          height: 0,
                          thickness: 1,
                          color: AppColors.lightBlue,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 10),
                AppButton(
                  text: LocaleKeys.done,
                  onTap: () {
                    if (onSelectedGender != null) {
                      onSelectedGender(Get.find<_GenderCtl>().selectedGender);
                    }
                    routeBack();
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      );
}

class _GenderCtl extends GetxController {
  EnumGender selectedGender = EnumGender.male;

  void selectGender(EnumGender gender) {
    selectedGender = gender;
    update();
  }
}

class _MyToggleButton extends StatelessWidget {
  const _MyToggleButton({
    required this.child,
    this.onTap,
    this.isSelected = false,
    this.bgColor = Colors.white,
  });

  final VoidCallback? onTap;
  final Widget child;
  final bool isSelected;
  final Color? bgColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap?.call();
      },
      child: Container(
        width: .infinity,
        alignment: .center,
        color: bgColor,
        padding: const .symmetric(vertical: 20),
        margin: .symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            child,
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: .circle,
                border: .all(
                  width: isSelected ? 6 : 2,
                  color: isSelected
                      ? AppColors.blueDarker
                      : AppColors.black.withValues(alpha: 0.2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

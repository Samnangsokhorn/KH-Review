import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/core/widgets/input/app_text_field.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/enum_gender.dart';
import 'package:travel_project/core/utils/date_util.dart';
import 'package:travel_project/features/app/base/view_models/base_controller.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/utils/validator_util.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/shared/widgets/input/date_drop_down_picker.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class DobGenderDialog extends AppDialog {
  final BaseController controller;
  DobGenderDialog({required this.controller})
    : super(
        padding: .all(10),
        builder: (context) => Form(
          key: controller.formKey,
          child: Column(
            children: [
              _SkipButton(),
              SizedBox(height: 5),
              SvgWidget(svg: AssetSVG.fillDobGender),
              SizedBox(height: 30),
              AppText(
                text: LocaleKeys.enterDobGender,
                fontWeight: .w600,
                fontSize: 18,
              ),
              SizedBox(height: 26),
              Card(
                shadowColor: AppColors.transparent,
                child: Obx(
                  () => DateDropDownPicker(
                    controller: controller.dobController.value,
                    initialDate: controller.initialdate.value,
                    onSelectedDate: (selectedDate) {
                      controller.initialdate.value =
                          selectedDate ?? DateTime.now();
                      controller.dobController.value.text = DateUtil.formatMDY(
                        selectedDate,
                      );
                    },
                  ),
                ),
              ),
              GenderWidget(controller: controller),
              SizedBox(height: 15),
              AppGradientButton(
                text: LocaleKeys.save,
                onTap: () {
                  if (controller.formKey.currentState!.validate()) {
                    controller.setDobGender();
                  }
                },
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
      );
}

class _SkipButton extends StatelessWidget {
  const _SkipButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: routeBack,
        child: AppText(
          text: LocaleKeys.skip,
          color: Theme.of(context).primaryColor,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

final GlobalKey _widgetKey = GlobalKey();

class GenderWidget extends StatelessWidget {
  const GenderWidget({super.key, required this.controller});

  final BaseController controller;

  void _showCustomDialog(double width) {
    Offset tapPosition = Offset.zero;

    final RenderBox renderBox =
        _widgetKey.currentContext!.findRenderObject() as RenderBox;
    final Offset position = renderBox.localToGlobal(Offset.zero);
    tapPosition = position;

    Get.dialog(
      Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: (tapPosition.dy + 60) - AppSize.st,
            child: AppCard(
              width: width,
              radius: 8,
              child: ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return _buildGenderCard(genders[index].label, () {
                    controller.genderController.value.text =
                        genders[index].label;
                    controller.genderValue = genders[index].value;
                    if (controller.formKey.currentState!.validate()) {}
                  }, context);
                },
                separatorBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Divider(height: 0, thickness: 0.5),
                  );
                },
                itemCount: genders.length,
              ),
            ),
          ),
        ],
      ),
      barrierColor: AppColors.transparent,
      transitionCurve: Curves.easeInBack,
      transitionDuration: Duration(milliseconds: 200),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          shadowColor: AppColors.transparent,
          child: Obx(
            () => AppTextField(
              key: _widgetKey,
              readOnly: true,
              onTap: () => _showCustomDialog(constraints.maxWidth),
              controller: controller.genderController.value,
              labelText: LocaleKeys.gender,
              isRequired: true,
              prefixIcon: SvgWidget(svg: AssetSVG.gender),
              suffixIcon: SvgWidget(svg: AssetSVG.arrowForward),
              validator: ValidatorUtil.gender,
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenderCard(
    String text,
    Function() onTap,
    BuildContext context,
  ) => GestureDetector(
    onTap: () {
      onTap();
      routeBack();
    },
    child: Container(
      width: .infinity,
      height: 50,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Theme.of(context).dialogTheme.backgroundColor ?? AppColors.white,
        borderRadius: .circular(16),
      ),
      padding: .symmetric(horizontal: 30),
      child: AppText(text: text.tr),
    ),
  );
}

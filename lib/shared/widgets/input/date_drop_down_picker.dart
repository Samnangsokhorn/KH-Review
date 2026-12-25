import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/core/widgets/input/app_text_field.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/validator_util.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/shared/widgets/others/custom_date_picker.dart';
import 'package:travel_project/shared/widgets/others/row_two_button.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

typedef OnSelectedDate = Function(DateTime?);

class DateDropDownPicker extends StatelessWidget {
  DateDropDownPicker({
    super.key,
    required this.controller,
    this.onSelectedDate,
    this.initialDate,
  });
  final OnSelectedDate? onSelectedDate;
  final TextEditingController controller;
  final DateTime? initialDate;

  final GlobalKey _widgetKey = GlobalKey();

  void _showCustomDialog(BuildContext context) {
    DateTime? selectedDate;
    Offset tapPosition = Offset.zero;
    final RenderBox renderBox =
        _widgetKey.currentContext?.findRenderObject() as RenderBox;
    final Offset position = renderBox.localToGlobal(Offset.zero);
    tapPosition = position;

    Get.dialog(
      Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            width: renderBox.size.width,
            top: (tapPosition.dy + renderBox.size.height + 8) - AppSize.st,
            child: AppCard(
              width: renderBox.size.width,
              height: 270,
              radius: 8,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomDatePicker(
                    initialDate: initialDate,
                    onChange: (datetime) {
                      selectedDate = datetime;
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: RowTwoButton(
                      leftButton: TwoButtonDetail(
                        text: LocaleKeys.cancel,
                        onTap: routeBack,
                      ),
                      rightButton: TwoButtonDetail(
                        text: LocaleKeys.okay,
                        isGradient: true,
                        onTap: () {
                          if (onSelectedDate != null) {
                            onSelectedDate!(selectedDate);
                            routeBack();
                          }
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                ],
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
    return AppTextField(
      key: _widgetKey,
      readOnly: true,
      controller: controller,
      onTap: () => _showCustomDialog(context),
      labelText: LocaleKeys.dateOfBirth,
      isRequired: true,
      prefixIcon: SvgWidget(svg: AssetSVG.date),
      suffixIcon: SvgWidget(svg: AssetSVG.arrowForward),
      validator: ValidatorUtil.dateOfBirth,
    );
  }
}

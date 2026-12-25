import 'package:flutter/material.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/shared/widgets/others/custom_date_picker.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class DateOfBirthBottomSheet extends AppBottomSheet {
  final void Function(DateTime?)? onSelected;

  static DateTime? currentDateTime;

  DateOfBirthBottomSheet({this.onSelected})
    : super(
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
                        text: LocaleKeys.dateOfBirth,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        maxLine: 3,
                      ),
                      AppText(
                        text: LocaleKeys.dobDesc,
                        fontSize: 11,
                        enableElipsis: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CustomDatePicker(
                  initialDate: currentDateTime,
                  onChange: (v) {
                    currentDateTime = v;
                  },
                ),
                const SizedBox(height: 30),
                AppButton(
                  text: LocaleKeys.done,
                  onTap: () {
                    onSelected?.call(currentDateTime);
                  },
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      );
}

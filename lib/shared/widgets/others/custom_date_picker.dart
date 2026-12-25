import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scroll_datetime_picker/scroll_datetime_picker.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class CustomDatePicker extends StatelessWidget {
  const CustomDatePicker({super.key, this.onChange, this.initialDate});

  final void Function(DateTime)? onChange;
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = Theme.of(context).textTheme.displayMedium
        ?.copyWith(
          decoration: TextDecoration.none,
          fontWeight: FontWeight.w400,
        );
    return ScrollDateTimePicker(
      itemExtent: 40,
      visibleItem: 5,
      onChange: (datetime) {
        onChange?.call(datetime);
      },
      dateOption: DateTimePickerOption(
        dateFormat: DateFormat('MMMddy'),
        minDate: DateTime(1900, 6),
        maxDate: DateTime.now(),
        initialDate: initialDate ?? DateTime(2000, 05, 05),
      ),
      centerWidget: DateTimePickerCenterWidget(
        builder: (context, constraints, child) => DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).dialogTheme.backgroundColor,
            border: Border.symmetric(
              horizontal: BorderSide(width: 0.5, color: AppColors.whiteDarker),
            ),
          ),
        ),
      ),
      style: DateTimePickerStyle(
        activeStyle: defaultTextStyle?.copyWith(
          fontSize: 20,
          letterSpacing: -0.5,
        ),
        inactiveStyle: defaultTextStyle?.copyWith(fontSize: 18),
        disabledStyle:
            defaultTextStyle?.copyWith(fontSize: 18) ?? AppTextStyle(),
      ),
    );
  }
}

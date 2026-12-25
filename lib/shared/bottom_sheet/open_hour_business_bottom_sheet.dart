import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/place/models/day_model.dart';
import 'package:travel_project/features/place/models/interval_model.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class OpenHourBottomSheet extends AppBottomSheet {
  final bool is24x7;
  final DayModel? dayOpen;
  OpenHourBottomSheet({this.dayOpen, this.is24x7 = false})
    : super(
        child: Column(
          mainAxisSize: .min,
          children: [
            const SizedBox(height: 15),
            for (int i = 0; i < 7; i++)
              Padding(
                padding: const .only(bottom: 20),
                child: Row(
                  mainAxisAlignment: .center,
                  children: [
                    Container(
                      width: 60,
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        text: _getDateLabel(i),
                        color: AppColors.whiteDarker,
                        enableElipsis: false,
                        textAlign: TextAlign.start,
                        fontSize: 13,
                      ),
                    ),
                    if (is24x7) const Gap(20),
                    Flexible(
                      child: AppText(
                        text: is24x7
                            ? LocaleKeys.open24Hours.tr
                            : '${_getDateValue(i, dayOpen: dayOpen).openTime} - ${_getDateValue(i, dayOpen: dayOpen).closeTime}',
                        enableElipsis: false,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}

IntervalModel _getDateValue(int index, {DayModel? dayOpen}) {
  switch (index) {
    case 0:
      return IntervalModel(
        openTime: dayOpen?.mon?.intervals?[0].openTime,
        closeTime: dayOpen?.mon?.intervals?[0].closeTime,
      );
    case 1:
      return IntervalModel(
        openTime: dayOpen?.tue?.intervals?[0].openTime,
        closeTime: dayOpen?.tue?.intervals?[0].closeTime,
      );
    case 2:
      return IntervalModel(
        openTime: dayOpen?.wed?.intervals?[0].openTime,
        closeTime: dayOpen?.wed?.intervals?[0].closeTime,
      );
    case 3:
      return IntervalModel(
        openTime: dayOpen?.thu?.intervals?[0].openTime,
        closeTime: dayOpen?.thu?.intervals?[0].closeTime,
      );
    case 4:
      return IntervalModel(
        openTime: dayOpen?.fri?.intervals?[0].openTime,
        closeTime: dayOpen?.fri?.intervals?[0].closeTime,
      );
    case 5:
      return IntervalModel(
        openTime: dayOpen?.sat?.intervals?[0].openTime,
        closeTime: dayOpen?.sat?.intervals?[0].closeTime,
      );
    case 6:
      return IntervalModel(
        openTime: dayOpen?.sun?.intervals?[0].openTime,
        closeTime: dayOpen?.sun?.intervals?[0].closeTime,
      );
    default:
      return IntervalModel(openTime: '', closeTime: '');
  }
}

String _getDateLabel(int index) {
  if (AppTranslationController.find.isENG) {
    switch (index) {
      case 0:
        return 'Mon';
      case 1:
        return 'Tue';
      case 2:
        return 'Wed';
      case 3:
        return 'Thu';
      case 4:
        return 'Fri';
      case 5:
        return 'Sat';
      case 6:
        return 'Sun';
      default:
        return '';
    }
  } else {
    switch (index) {
      case 0:
        return 'ចន្ទ';
      case 1:
        return 'អង្គារ';
      case 2:
        return 'ពុធ';
      case 3:
        return 'ព្រហ';
      case 4:
        return 'សុក្រ';
      case 5:
        return 'សៅរ៍';
      case 6:
        return 'អាទិត្យ';
      default:
        return '';
    }
  }
}

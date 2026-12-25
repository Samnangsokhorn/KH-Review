import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/place/models/place_model.dart';
import 'package:travel_project/shared/widgets/card/mention_place_card.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/distance_util.dart';

class MentionPlaceBottomSheet {
  static show(List<PlaceModel> listPlace, {bool isNearby = false}) {
    return Get.bottomSheet(
      Material(
        color: Get.theme.bottomSheetTheme.backgroundColor,
        borderRadius: bottomSheetRadius,
        child: Column(
          mainAxisSize: .min,
          children: [
            const BottomSheetIndicator(),
            const Gap(10),
            AppText(text: LocaleKeys.location, fontWeight: .w500, fontSize: 15),
            const Gap(6),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: .min,
                  spacing: 10,
                  children: [
                    const Gap(1),
                    ...listPlace.map((placeModel) {
                      return MentionPlaceCard(
                        placeModel: placeModel,
                        margin: const .symmetric(horizontal: 7),
                        labelDistanceFrom: isNearby
                            ? '${DistanceUtil.format(placeModel.distance ?? 0.0)} ${LocaleKeys.yourLocation.tr}'
                            : null,
                      );
                    }),
                    Gap(AppSize.sb),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

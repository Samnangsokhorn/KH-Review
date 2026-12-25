import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class EditDeleteBottomSheet extends AppBottomSheet {
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showCancel;

  EditDeleteBottomSheet({this.onEdit, this.onDelete, this.showCancel = true})
    : super(
        child: Column(
          mainAxisSize: .min,
          children: [
            GestureDetector(
              onTap: () {
                onEdit?.call();
              },
              child: Container(
                width: double.infinity,
                height: 50,
                margin: .symmetric(horizontal: 10),
                alignment: .center,
                decoration: BoxDecoration(
                  color: AppColors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AppText(text: LocaleKeys.edit, color: AppColors.blue),
              ),
            ),
            Divider(
              height: 5,
              color: Color(0xFFF3F8FF),
              thickness: Get.isDarkMode ? 0.5 : 1,
              indent: 10,
              endIndent: 10,
            ),
            GestureDetector(
              onTap: () {
                onDelete?.call();
              },
              child: Container(
                width: double.infinity,
                height: 50,
                margin: .symmetric(horizontal: 10),
                alignment: .center,
                decoration: BoxDecoration(
                  color: AppColors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AppText(text: LocaleKeys.delete, color: AppColors.red),
              ),
            ),
            if (showCancel) ...[
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                margin: .symmetric(horizontal: 10),
                child: AppButton(
                  onTap: routeBack,
                  radius: 14,
                  text: LocaleKeys.cancel,
                  backgroundColor: AppColors.whiteF8,
                  textColor: AppColors.black,
                ),
              ),
            ],
            SizedBox(height: 10),
          ],
        ),
      );
}

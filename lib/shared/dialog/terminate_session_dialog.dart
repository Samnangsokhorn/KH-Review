import 'package:flutter/material.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class TerminateSessionDialog extends AppDialog {
  final VoidCallback? onOk;
  TerminateSessionDialog({this.onOk})
    : super(
        builder: (context) => Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            const SizedBox(height: 30),
            AppText(
              text: 'អ្នកត្រូវបានចាកចេញពីគណនី',
              fontSize: 15,
              fontWeight: .w600,
              maxLine: 2,
            ),
            const SizedBox(height: 15),
            AppText(
              text:
                  'ការចូលប្រើគណនីរបស់អ្នកនៅលើឧបករណ៍នេះត្រូវបានបញ្ចប់។ សូមចូលគណនីឡើងវិញ ដើម្បីបន្តប្រើប្រាស់ KH-Review។',
              fontSize: 11,
              color: AppColors.whiteDarker,
              enableElipsis: false,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: .infinity,
              child: AppButton(
                text: 'អ្នកត្រូវបានចាកចេញពីគណនី',
                onTap: () {
                  routeBack();
                  onOk?.call();
                },
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      );
}

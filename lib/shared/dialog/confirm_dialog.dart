import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ConfirmDialog extends AppDialog {
  final String? title;
  final String description;
  final String labelCancel;
  final String labelOkay;
  final Color? cancelColor;
  final Color? okayColor;
  final VoidCallback? onOkay;
  final VoidCallback? onCancel;

  ConfirmDialog({
    this.title,
    required this.description,
    required this.labelCancel,
    required this.labelOkay,
    this.cancelColor,
    this.okayColor,
    this.onCancel,
    this.onOkay,
  }) : super(
         builder: (context) => Column(
           crossAxisAlignment: .start,
           children: [
             if (title != null)
               Padding(
                 padding: .only(top: 10, left: 5, right: 5),
                 child: AppText(
                   text: title,
                   fontSize: 14,
                   enableElipsis: false,
                   fontWeight: .w500,
                 ),
               ),
             Padding(
               padding: const .symmetric(vertical: 10, horizontal: 5),
               child: AppText(
                 text: description,
                 fontSize: 13,
                 enableElipsis: false,
               ),
             ),
             Row(
               crossAxisAlignment: .end,
               mainAxisAlignment: .end,
               children: [
                 TextButton(
                   style: ButtonStyle(
                     overlayColor: .all(
                       AppColors.black.withValues(alpha: 0.05),
                     ),
                   ),
                   onPressed: () {
                     onCancel?.call();
                   },
                   child: AppText(
                     text: labelCancel,
                     color:
                         cancelColor ??
                         Theme.of(context).textTheme.displayMedium?.color
                             ?.withValues(alpha: 0.5),
                     fontSize: 13,
                   ),
                 ),
                 TextButton(
                   style: ButtonStyle(
                     overlayColor: .all(
                       AppColors.black.withValues(alpha: 0.05),
                     ),
                   ),
                   onPressed: () {
                     onOkay?.call();
                   },
                   child: AppText(
                     text: labelOkay,
                     color: okayColor ?? AppColors.blueDarker,
                     fontSize: 13,
                   ),
                 ),
               ],
             ),
           ],
         ),
       );
}

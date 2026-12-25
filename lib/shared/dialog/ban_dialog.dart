import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/widgets/dialog/app_dialog.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class BanDialog extends AppDialog {
  final String title;
  final String description;

  BanDialog({
    required this.title,
    required this.description,
    super.alignment = .center,
    super.barrierColor,
  }) : super(
         padding: .zero,
         backgroundColor: AppColors.transparent,
         builder: (context) => SafeArea(
           child: Container(
             decoration: BoxDecoration(
               boxShadow: [
                 BoxShadow(
                   color: HexColor.fromHex('#052247').withValues(alpha: 0.15),
                   offset: Offset(0, 5),
                   blurRadius: 15,
                   spreadRadius: 1,
                 ),
               ],
             ),
             child: Stack(
               alignment: .topRight,
               children: [
                 Container(
                   margin: .all(8.5),
                   padding: .all(10),
                   decoration: BoxDecoration(
                     borderRadius: .circular(12),
                     color: Theme.of(context).dialogTheme.backgroundColor,
                   ),
                   child: Row(
                     mainAxisSize: .min,
                     crossAxisAlignment: .start,
                     children: [
                       Container(
                         padding: .all(4),
                         decoration: BoxDecoration(
                           color: HexColor.fromHex(
                             '#F55757',
                           ).withValues(alpha: 0.1),
                           shape: .circle,
                         ),
                         child: Icon(
                           Icons.block,
                           color: AppColors.red,
                           size: 22,
                         ),
                       ),
                       SizedBox(width: 8),
                       Flexible(
                         child: Padding(
                           padding: const .symmetric(vertical: 4),
                           child: Column(
                             mainAxisSize: .min,
                             crossAxisAlignment: .start,
                             children: [
                               AppText(
                                 text: title,
                                 fontWeight: .w700,
                                 fontSize: 12.5,
                               ),
                               const SizedBox(height: 5),
                               AppText(
                                 text: description,
                                 color: Theme.of(context)
                                     .textTheme
                                     .displayMedium
                                     ?.color
                                     ?.withValues(alpha: 0.7),
                                 fontSize: 11.3,
                                 enableElipsis: false,
                               ),
                             ],
                           ),
                         ),
                       ),
                     ],
                   ),
                 ),
                 GestureDetector(
                   onTap: () {
                     if (Get.isDialogOpen ?? false) routeBack();
                   },
                   child: Container(
                     padding: .all(3),
                     decoration: BoxDecoration(
                       color: AppColors.white,
                       shape: .circle,
                       boxShadow: [
                         BoxShadow(
                           color: AppColors.black.withValues(alpha: 0.2),
                           offset: Offset(0, 3),
                           blurRadius: 3,
                         ),
                       ],
                     ),
                     child: Icon(
                       Icons.cancel,
                       color: AppColors.black.withValues(alpha: 0.8),
                       size: 20,
                     ),
                   ),
                 ),
               ],
             ),
           ),
         ),
       );
}

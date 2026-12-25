import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ShareBottomSheet extends AppBottomSheet {
  final VoidCallback? onOpen;
  final VoidCallback? oMessageSharingTap;
  final VoidCallback? onReportTap;
  final bool showShareTo;

  ShareBottomSheet({
    this.onOpen,
    super.onClose,
    this.oMessageSharingTap,
    this.onReportTap,
    this.showShareTo = true,
  }) : super(
         onShow: onOpen,
         child: SizedBox(
           height: 100,
           child: SingleChildScrollView(
             scrollDirection: Axis.horizontal,
             child: Row(
               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
               children: [
                 SizedBox(width: 10),
                 if (showShareTo) ...[
                   _shareWidget(
                     label: 'Share to',
                     icon: AssetSVG.share1Fill,
                     iconBgColor: AppColors.blueDarker,
                     iconColor: AppColors.white,
                   ),
                   SizedBox(width: 20),
                 ],
                 _shareWidget(
                   label: 'Message',
                   icon: AssetSVG.comment1,
                   onTap: oMessageSharingTap,
                 ),
                 SizedBox(width: 20),
                 _shareWidget(
                   label: 'Report',
                   icon: AssetSVG.report,
                   iconBgColor: HexColor.fromHex('#FFF2F2'),
                   onTap: onReportTap,
                 ),
                 SizedBox(width: 20),
                 _shareWidget(label: 'Copy Link', icon: AssetSVG.link),
                 SizedBox(width: 20),
                 _shareWidget(label: 'Facebook', icon: AssetSVG.facebook),
                 SizedBox(width: 20),
                 _shareWidget(
                   label: 'Instagram',
                   icon: AssetSVG.instagram,
                   iconBgColor: HexColor.fromHex('#FFF1F0'),
                 ),
                 Padding(
                   padding: EdgeInsets.only(left: 20, right: 10),
                   child: Column(
                     mainAxisSize: MainAxisSize.min,
                     children: [
                       Container(
                         width: 55,
                         height: 55,
                         decoration: BoxDecoration(
                           color: AppColors.lightBlue,
                           shape: BoxShape.circle,
                         ),
                         child: Center(child: Icon(Icons.more_horiz, size: 30)),
                       ),
                       SizedBox(height: 5),
                       AppText(
                         text: LocaleKeys.other,
                         fontSize: 13,
                         enableResponsive: false,
                       ),
                     ],
                   ),
                 ),
               ],
             ),
           ),
         ),
       );
}

Widget _shareWidget({
  required String label,
  required String icon,
  Color? iconBgColor,
  Color? iconColor,
  VoidCallback? onTap,
}) {
  return GestureDetector(
    onTap: () {
      if (onTap != null) {
        onTap();
      }
    },
    child: Padding(
      padding: EdgeInsets.only(left: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: iconBgColor ?? AppColors.lightBlue,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgWidget(
                svg: icon,
                width: 30,
                height: 30,
                color: iconColor,
              ),
            ),
          ),
          SizedBox(height: 5),
          AppText(text: label, fontSize: 13, enableResponsive: false),
        ],
      ),
    ),
  );
}

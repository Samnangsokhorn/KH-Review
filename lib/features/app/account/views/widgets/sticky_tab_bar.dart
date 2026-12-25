import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/shared/widgets/tab/tab_rounded_indicator_widget.dart';

class StickyTabBar extends SliverAppBar {
  final TabController tabController;
  final List<String> listTab;
  final int currentIdx;
  final bool isTabScrollable;

  StickyTabBar({
    super.key,
    required this.listTab,
    required this.tabController,
    this.currentIdx = 0,
    this.isTabScrollable = true,
  }) : super(
         pinned: true,
         toolbarHeight: kToolbarHeight,
         elevation: 0,
         primary: false,
         leadingWidth: 0,
         leading: SizedBox.shrink(),
         title: SizedBox(
           width: .infinity,
           child: Column(
             crossAxisAlignment: .start,
             children: [
               TabRoundedIndicatorWidget(
                     tabController: tabController,
                     padding: .zero,
                     color: AppColors.blue,
                     labelRightPadding: 0,
                     isScrollable: isTabScrollable,
                     children: List.generate(
                       listTab.length,
                       (index) => Tab(
                         child: SizedBox(
                           width: 80,
                           child: SvgWidget(
                             svg: listTab[index],
                             color: currentIdx == index
                                 ? AppColors.blueDarker
                                 : HexColor.fromHex('#94AAC2'),
                             width: 22,
                             height: 22,
                           ),
                         ),
                       ),
                     ),
                   )
                   .animate(
                     autoPlay: true,
                     onComplete: (controller) {
                       controller.reverse();
                     },
                   )
                   .slideX(
                     begin: 0,
                     end: 0.2,
                     delay: Duration(milliseconds: 300),
                     duration: Duration(milliseconds: 300),
                     curve: Curves.linearToEaseOut,
                   ),
               Divider(
                 height: 0,
                 color: AppColors.lightBlue,
                 thickness: Get.isDarkMode ? 0.2 : 1,
               ),
             ],
           ),
         ),
       );
}

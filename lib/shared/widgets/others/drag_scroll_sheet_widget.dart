import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';

class DragScrollSheetWidget extends StatelessWidget {
  const DragScrollSheetWidget({
    super.key,
    this.controller,
    required this.children,
    this.maxSize = 0.9,
    this.smallerSnap = 0.5,
    this.initialSize = 0.7,
    this.bottomWidget,
    this.topWidget,
  });

  final DraggableScrollableController? controller;
  final List<Widget> children;
  final double maxSize;
  final double smallerSnap;
  final double initialSize;
  final Widget? bottomWidget;
  final Widget? topWidget;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: DraggableScrollableSheet(
        controller: controller,
        expand: false,
        snap: true,
        initialChildSize: initialSize,
        minChildSize: 0.25,
        maxChildSize: maxSize,
        snapSizes: [smallerSnap, maxSize],
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: bottomSheetRadius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BottomSheetIndicator(),
                SizedBox(height: 5),
                topWidget ?? SizedBox(),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: children,
                    ),
                  ),
                ),
                if (bottomWidget != null) bottomWidget!,
              ],
            ),
          );
        },
      ),
    );
  }
}

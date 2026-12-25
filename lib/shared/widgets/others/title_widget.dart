import 'package:flutter/material.dart';
import 'package:travel_project/shared/widgets/others/all_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class TitleWidget extends StatelessWidget {
  const TitleWidget({
    super.key,
    required this.title,
    this.titleColor,
    this.fontWeight,
    this.showAll = true,
    this.showStyleUnderTitle = false,
    this.marginTop,
    this.onAllTap,
  });

  final String title;
  final Color? titleColor;
  final FontWeight? fontWeight;
  final bool showAll;
  final bool showStyleUnderTitle;
  final double? marginTop;
  final void Function()? onAllTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(top: marginTop ?? 8, left: 10, right: 10),
      child: Row(
        mainAxisAlignment: showAll ? .spaceBetween : .start,
        crossAxisAlignment: .center,
        children: [
          Flexible(
            child: Padding(
              padding: .only(bottom: 8, right: 15, top: 8),
              child: AppText(
                text: title,
                color: titleColor,
                fontWeight: fontWeight ?? .w500,
                fontSize: 15,
              ),
            ),
          ),
          if (showAll)
            AllWidget(
              onTap: () {
                if (onAllTap != null && showAll) onAllTap!();
              },
            ),
        ],
      ),
    );
  }
}

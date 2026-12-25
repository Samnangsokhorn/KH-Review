import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class IconLabelAmenityWidget extends StatelessWidget {
  const IconLabelAmenityWidget({
    super.key,
    required this.icon,
    required this.text,
    this.size = 10,
    this.enableResponsive = true,
  });

  final String icon;
  final String text;
  final double size;
  final bool enableResponsive;

  @override
  Widget build(BuildContext context) {
    final getSize = enableResponsive ? getResponsive(size + 2) : size;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgWidget(svg: icon, width: getSize, height: getSize),
        SizedBox(width: 8),
        AppText(text: text, fontSize: getSize, enableResponsive: false),
      ],
    );
  }
}

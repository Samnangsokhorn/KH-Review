import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';

class ToggleCheckWidget extends StatefulWidget {
  const ToggleCheckWidget({super.key});

  @override
  State<ToggleCheckWidget> createState() => _ToggleCheckWidgetState();
}

class _ToggleCheckWidgetState extends State<ToggleCheckWidget> {
  bool isSelected = false;
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        setState(() {
          isSelected = !isSelected;
        });
      },
      icon: SvgWidget(svg: isSelected ? AssetSVG.checked : AssetSVG.circle),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class EmptyMomentWidget extends StatelessWidget {
  const EmptyMomentWidget({super.key, this.iconSize = 60});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgWidget(svg: AssetSVG.emptyMoment, width: iconSize, height: iconSize),
        SizedBox(height: 7),
        AppText(
          text: 'មិនទាន់មានវីដេអូ',
          fontSize: 13.5,
          color: HexColor.fromHex('#D5D3D3'),
        ),
      ],
    );
  }
}

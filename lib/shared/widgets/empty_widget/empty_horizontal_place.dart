import 'package:flutter/material.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_gif.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class EmptyHorizontalPlace extends StatelessWidget {
  const EmptyHorizontalPlace({
    super.key,
    this.title = 'នៅមិនទាន់មានទីតាំងនៅក្បែរអ្នក',
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Image.asset(AssetGIF.emptyPlace, height: 120),
          AppText(
            text: title,
            color: HexColor.fromHex('#BFCAD7'),
            enableElipsis: false,
            textAlign: .center,
            fontWeight: .w500,
            fontSize: 12.5,
          ),
        ],
      ),
    );
  }
}

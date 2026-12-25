import 'package:flutter/material.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_gif.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class EmptyVerticalPlace extends StatelessWidget {
  const EmptyVerticalPlace({super.key, this.title = 'នៅមិនទាន់មានទីតាំងទេ'});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 30),
        Image.asset(AssetGIF.emptyPlace, height: 180),
        AppText(
          text: title,
          color: HexColor.fromHex('#BFCAD7'),
          enableElipsis: false,
          textAlign: .center,
        ),
        const SizedBox(height: 25),
        Center(
          child: Row(
            mainAxisSize: .min,
            children: [
              Container(
                padding: const .all(10),
                decoration: BoxDecoration(
                  borderRadius: .circular(35),
                  gradient: LinearGradient(
                    colors: [
                      HexColor.fromHex('#0178FE'),
                      HexColor.fromHex('#0178FE'),
                    ],
                  ),
                ),
                child: const Row(
                  mainAxisSize: .min,
                  children: [
                    SvgWidget(svg: AssetSVG.addPlace),
                    SizedBox(width: 10),
                    AppText(
                      text: 'ស្នើរដាក់បញ្ចូលទីតាំង',
                      color: AppColors.white,
                      fontSize: 11.5,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

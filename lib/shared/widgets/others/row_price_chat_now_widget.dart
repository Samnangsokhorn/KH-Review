import 'package:flutter/material.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button_1.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class RowPriceChatNowWidget extends StatelessWidget {
  const RowPriceChatNowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(text: 'តម្លៃសរុប:', color: AppColors.whiteDarker),
                    AppText(
                      text: '\$48.00',
                      fontWeight: FontWeight.w700,
                      color: HexColor.fromHex('#250647'),
                      fontSize: 22,
                    ),
                  ],
                ),
                SizedBox(width: 50),
                Expanded(
                  child: AppGradientButton1(
                    height: 50,
                    onTap: () {},
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        SvgWidget(svg: AssetSVG.chat1, color: AppColors.white),
                        SizedBox(width: 10),
                        AppText(text: 'Chat Now', color: AppColors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

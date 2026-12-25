import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button_1.dart';
import 'package:travel_project/shared/widgets/others/drag_scroll_sheet_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/feature_widget.dart';
import 'package:travel_project/shared/widgets/others/price_1_widget.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/shared/widgets/others/up_to_percent_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

mixin BusinessDetailBottomSheet {
  static void show(DraggableScrollableController bottomSheetController) {
    Get.bottomSheet(
      isDismissible: true,
      isScrollControlled: true,
      DragScrollSheetWidget(
        bottomWidget: _bottomWidget(),
        children: [
          CustomCachedImage(
            radius: 20,
            width: double.infinity,
            fit: BoxFit.fitHeight,
            image:
                'https://img-s-msn-com.akamaized.net/tenant/amp/entityid/AA1tOAWd.img?w=700&h=465&m=6&x=120&y=120&s=280&d=280',
            height: getResponsive(230),
          ),
          Row(
            children: const [
              Expanded(
                child: AppText(
                  text: 'Scoopy',
                  fontWeight: FontWeight.w600,
                  maxLine: 2,
                ),
              ),
              SizedBox(width: 10),
              Price1Widget(enableResponsive: true, isDiscount: true),
              AppText(text: ' /per day', color: AppColors.whiteDarker),
            ],
          ).marginOnly(top: 10),
          UpToPercentWidget(),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.start,
              spacing: 10,
              runSpacing: 10,
              children: const [
                FeatureWidget(text: 'Include Helmet'),
                FeatureWidget(text: 'Include Helmet'),
                FeatureWidget(text: 'Include Helmet'),
                FeatureWidget(text: 'Include Helmet'),
                FeatureWidget(text: 'Include Helmet'),
              ],
            ),
          ).marginSymmetric(vertical: 10),
          AppText(
            text: 'ការពិពណ៌នា',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ).marginOnly(bottom: 8),
          AppText(
            text:
                'ទីតាំងទទួលម៉ូតូ៖ ផ្លូវស៊ីវត្ថា,ភូមិមណ្ឌល១ សង្កាត់ស្វាយដង្គុំ ក្រុងសៀមរាប ខេត្តសៀមរាបម៉ោងបើក៖ 04:00AM -10:00PM\nគោលការណ៍ជួល:\nទីតាំងទទួលម៉ូតូ៖ ផ្លូវស៊ីវត្ថា,ភូមិមណ្ឌល១ សង្កាត់ស្វាយដង្គុំ ក្រុងសៀមរាប ខេត្តសៀមរាបម៉ោងបើក៖ 04:00AM -10:00PM\nគោលការណ៍ជួល:\nទីតាំងទទួលម៉ូតូ៖ ផ្លូវស៊ីវត្ថា,ភូមិមណ្ឌល១ សង្កាត់ស្វាយដង្គុំ ក្រុងសៀមរាប ខេត្តសៀមរាបម៉ោងបើក៖ 04:00AM -10:00PM\nគោលការណ៍ជួល:\nទីតាំងទទួលម៉ូតូ៖ ផ្លូវស៊ីវត្ថា,ភូមិមណ្ឌល១ សង្កាត់ស្វាយដង្គុំ ក្រុងសៀមរាប ខេត្តសៀមរាបម៉ោងបើក៖ 04:00AM -10:00PM\nគោលការណ៍ជួល:\n',
            enableElipsis: false,
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: HexColor.fromHex('#FFF9F9')),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                AppText(text: 'ចំណាំ:', fontWeight: FontWeight.w600),
                AppText(
                  text:
                      'អ្នក​ប្រើ​ប្រាស់ត្រូវ​តែ​​​ទំនាក់ទំនង​ទៅ​ម្ចាស់​ទីតាំងដោយផ្ទាល់ដើម្បីទទួល​បាន​ព័ត៌មាន​បន្ថែម​ទៀត​',
                  fontSize: 12,
                  enableElipsis: false,
                ),
              ],
            ).paddingAll(10),
          ).marginOnly(bottom: 30),
        ],
      ),
    );
  }

  static Widget _bottomWidget() => SafeArea(
    child: DecoratedBox(
      decoration: BoxDecoration(color: AppColors.white),
      child: AppGradientButton1(
        height: 50,
        radius: 15,
        onTap: () {},
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            SvgWidget(svg: AssetSVG.chat1, color: AppColors.white),
            SizedBox(width: 10),
            AppText(text: 'បន្តឆាតជាមួយម្ចាស់ទីតាំង', color: AppColors.white),
          ],
        ),
      ).marginSymmetric(horizontal: 15, vertical: 8),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/input/text_field_fixed_border.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

mixin MessageSharingBottomSheet {
  static void show({bool isPostAsVideo = true}) {
    Get.bottomSheet(
      isDismissible: true,
      isScrollControlled: true,
      ignoreSafeArea: false,
      barrierColor: AppColors.transparent,
      DraggableScrollableSheet(
        expand: false,
        snap: true,
        initialChildSize: 0.7,
        minChildSize: 0.25,
        maxChildSize: 0.9,
        snapSizes: const [0.5, 0.9],
        builder: (context, scrollController) {
          return GestureDetector(
            onTap: dismissKeyboard,
            child: Material(
              elevation: 0,
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              child: Column(
                children: [
                  BottomSheetIndicator(),
                  SizedBox(height: 10),
                  Expanded(
                    child: CustomScrollView(
                      controller: scrollController,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Container(
                            width: double.infinity,
                            height: 350,
                            color: AppColors.white,
                            child: Column(
                              children: [
                                Expanded(
                                  child: AppCard(
                                    radius: 15,
                                    margin: .only(bottom: 5),
                                    width: 200,
                                    child: isPostAsVideo
                                        ? _videoContentWidget()
                                        : _postContentWidget(),
                                  ),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    hintText:
                                        '${LocaleKeys.writeAMessage.tr}...',
                                    border: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                  ),
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverStickyHeader.builder(
                          builder: (context, state) => Container(
                            height: 60.0,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 5,
                            ),
                            color: AppColors.white,
                            child: TextFieldFixedBorder(),
                          ),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _sendToCard(),
                              childCount: 30,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _sendToCard() => ListTile(
    leading: CircleAvatar(
      backgroundImage: NetworkImage(
        'https://t3.ftcdn.net/jpg/02/43/12/34/360_F_243123463_zTooub557xEWABDLk0jJklDyLSGl2jrr.jpg',
      ),
    ),
    title: AppText(
      text: 'Maren George',
      enableResponsive: false,
      fontWeight: FontWeight.w600,
      fontSize: 17,
    ),
    subtitle: AppText(
      text: '@pheak0012',
      enableResponsive: false,
      color: AppColors.whiteDarker,
      fontSize: 13,
    ),
    onTap: () {},
    trailing: Container(
      width: 60,
      margin: EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.blueDarker,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: AppText(
          text: 'Send',
          enableResponsive: false,
          color: AppColors.white,
        ),
      ),
    ),
  );

  static Widget _postContentWidget() => Column(
    children: [
      Expanded(
        child: Stack(
          children: const [
            CustomCachedImage(
              radius: 15,
              height: double.infinity,
              image:
                  'https://cambodiabucketlist.com/wp-content/uploads/2025/04/3-of-the-best-accommodations-in-Phnom-Penh-Cambodia-Asia.jpeg',
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  SvgWidget(svg: AssetSVG.gallery1),
                  SizedBox(width: 5),
                  SvgWidget(svg: AssetSVG.videoPause, width: 18, height: 18),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          children: [
            AppText(
              text:
                  'កាហ្វេ Outdoor ទាំង៥កន្លែងក្នុង ក្រុង សៀមរាប អាចអង្គុយលេងបានតាមមាត់ស្ទឹង',
              fontWeight: FontWeight.w600,
              enableResponsive: false,
              fontSize: 15,
              maxLine: 1,
            ),
            SizedBox(height: 8),
            _rowProfileWidget(),
          ],
        ),
      ),
    ],
  );

  static Widget _videoContentWidget() => Stack(
    children: [
      CustomCachedImage(
        width: double.infinity,
        height: double.infinity,
        radius: 15,
        image:
            'https://cambodiabucketlist.com/wp-content/uploads/2025/04/3-of-the-best-accommodations-in-Phnom-Penh-Cambodia-Asia.jpeg',
      ),
      Positioned(top: 8, right: 8, child: SvgWidget(svg: AssetSVG.video)),
      Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.black.withValues(alpha: 0),
                AppColors.black.withValues(alpha: 0.5),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        bottom: 8,
        left: 8,
        right: 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rowProfileWidget(labelColor: AppColors.white),
            SizedBox(height: 4),
            AppText(
              text:
                  'កាហ្វេ Outdoor ទាំង៥កន្លែងក្នុង ក្រុង សៀមរាប អាចអង្គុយលេងបានតាមមាត់ស្ទឹង',
              fontWeight: FontWeight.w600,
              enableResponsive: false,
              fontSize: 15,
              color: AppColors.white,
            ),
          ],
        ),
      ),
    ],
  );

  static Widget _rowProfileWidget({Color? labelColor}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomCachedImage(
        radius: 100,
        width: 17,
        height: 17,
        image:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcStpNEOfqQbvLqR02cwxxViek0Dg9v1lDGWlQ&s',
      ),
      SizedBox(width: 8),
      Expanded(
        child: AppText(
          text: 'Khmer App',
          color: labelColor ?? AppColors.whiteDarker,
          enableResponsive: false,
          maxLine: 1,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/features/category/models/category_model.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/blur_wrapper.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class MapHeader extends StatelessWidget implements PreferredSizeWidget {
  const MapHeader({super.key, required this.c});
  final MlMapController c;

  String get currenSessionTag =>
      AuthenticationService.instance.currentSessionTag;

  HomeController get homeController =>
      Get.find<HomeController>(tag: currenSessionTag);

  @override
  Size get preferredSize => const Size.fromHeight(130);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final appBarBG =
        Theme.of(context).appBarTheme.backgroundColor ?? AppColors.white;
    return Obx(() {
      if (c.isRouting) {
        return const PreferredSize(
          preferredSize: .zero,
          child: SizedBox.shrink(),
        );
      }
      return AnimatedOpacity(
        duration: Duration(milliseconds: 300),
        opacity: c.mode == .placeDetail ? 0 : 1,
        child: Column(
          mainAxisSize: .min,
          children: [
            BlurWrapper(
              blur: 1,
              child: Container(
                padding: .only(top: topPadding + 8, bottom: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: .topCenter,
                    end: .bottomCenter,
                    colors: [
                      appBarBG,
                      appBarBG.withValues(alpha: 0.08),
                      AppColors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    const Gap(10),
                    Expanded(
                      child: AnimatedOpacity(
                        duration: Duration(milliseconds: 300),
                        opacity: c.mode == .explore ? 1 : 0,
                        curve: Curves.fastOutSlowIn,
                        child: IgnorePointer(
                          ignoring: c.mode != .explore,
                          child: AppCard(
                            radius: 36,
                            child: TextField(
                              style: const AppTextStyle(),
                              decoration: InputDecoration(
                                enabled: false,
                                filled: true,
                                fillColor: Theme.of(
                                  context,
                                ).appBarTheme.backgroundColor,
                                hintText: LocaleKeys.searchPlaces.tr,
                                border: OutlineInputBorder(
                                  borderRadius: .circular(36),
                                  borderSide: .none,
                                ),
                                prefixIcon: Padding(
                                  padding: const .all(12),
                                  child: SvgWidget(
                                    svg: AssetSVG.search,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.displayMedium?.color,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: .only(left: 20),
                      child: GestureDetector(
                        onTap: () async {
                          // final province = controller.provinceMatchesCurrentPosition
                          //     ?.toMap();
                          // final result =
                          await GoRoutes(
                            routeName: RouteName.searchProvinceScreen,
                            // arguments: {'currentProvince': province},
                          ).toNamed();
                          // if (result != null && result is ProvinceModel) {
                          //   controller.selectProvinceAndRefreshContent(result);
                          // }
                        },
                        child: Container(
                          color: AppColors.transparent,
                          margin: const .only(right: 10),
                          child: Row(
                            mainAxisSize: .min,
                            children: [
                              SvgWidget(
                                svg: AssetSVG.location2,
                                width: 12,
                                color: Theme.of(
                                  context,
                                ).appBarTheme.foregroundColor,
                              ),
                              const Gap(5),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: AppSize.appWidth * 0.35,
                                ),
                                child: AppText(
                                  text: 'សៀមរាប',
                                  fontWeight: .w600,
                                  enableResponsive: false,
                                  fontSize: 18,
                                  color: Theme.of(
                                    context,
                                  ).appBarTheme.foregroundColor,
                                ),
                              ),
                              const Gap(3),
                              SvgWidget(
                                svg: AssetSVG.arrowDown,
                                color: Theme.of(
                                  context,
                                ).appBarTheme.foregroundColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedOpacity(
              opacity: c.mode == .savePlace || c.mode == .placeDetail ? 0 : 1,
              duration: Duration(milliseconds: 300),
              curve: Curves.fastOutSlowIn,
              child: IgnorePointer(
                ignoring: c.mode == .savePlace || c.mode == .placeDetail,
                child: Padding(
                  padding: const .only(bottom: 10),
                  child: SingleChildScrollView(
                    key: Key('show-category'),
                    scrollDirection: .horizontal,
                    child: Padding(
                      padding: const .only(left: 10, right: 10, top: 2),
                      child: Row(
                        spacing: 10,
                        children: [
                          _CategoryWidget(
                            categoryModel: CategoryModel(categoryKh: 'ទាំងអស់'),
                          ),
                          ...homeController.listCategoryModel.map(
                            (c) => _CategoryWidget(categoryModel: c),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _CategoryWidget extends StatelessWidget {
  const _CategoryWidget({required this.categoryModel});
  final CategoryModel categoryModel;

  String get icon => checkNull(categoryModel.icon2d?.small);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 15,
      padding: const .symmetric(horizontal: 10, vertical: 5),
      border: .all(width: 1, color: AppColors.white),
      color: Theme.of(
        context,
      ).appBarTheme.backgroundColor?.withValues(alpha: 0.9),
      child: Row(
        mainAxisSize: .min,
        children: [
          if (icon.isNotEmpty) ...[
            CustomCachedImage(image: icon, height: 20, width: 20),
            const Gap(7),
          ] else
            const SizedBox(height: 20),
          AppText(text: checkNull(categoryModel.categoryKh), fontSize: 12),
        ],
      ),
    );
  }
}

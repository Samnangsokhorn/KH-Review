import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/network/network_status.dart';
import 'package:travel_project/features/area/models/area_model.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/fail_widget/fail_widget.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class HorizontalListIsland extends StatelessWidget {
  const HorizontalListIsland({
    super.key,
    required this.listArea,
    this.state = .loading,
  });
  final List<AreaModel> listArea;
  final NetworkStatus state;

  @override
  Widget build(BuildContext context) {
    if (state.isFailed) return const FailureWidget();
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: state.isLoading ? 10 : listArea.length,
      itemBuilder: (context, index) {
        if (state.isLoading) return _loadingWidget(index);
        return AppCard(
          onTap: () {
            GoRoutes(
              routeName: RouteName.islandDetailScreen,
              arguments: {
                'listArea': listArea,
                'selectedArea': listArea[index],
              },
            ).toNamed();
          },
          width: 125,
          margin: .only(
            left: index == 0 ? 5 : 0,
            right: index == listArea.length - 1 ? 5 : 3,
            bottom: 10,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: .circular(6),
              gradient: Theme.brightnessOf(context) == .dark
                  ? null
                  : GradientColors.islandCardColor(),
            ),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  child: CustomCachedImage(
                    width: .infinity,
                    radius: 5,
                    image: checkNull(listArea[index].cover?.url),
                  ),
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const .all(6),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      AppText(
                        text: AppTranslationController.find.isENG
                            ? checkNull(listArea[index].nameEn)
                            : checkNull(listArea[index].nameKh),
                        enableResponsive: false,
                        fontWeight: FontWeight.w600,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const SvgWidget(
                            svg: AssetSVG.location1,
                            color: AppColors.whiteDarker,
                            width: 10.5,
                            height: 10.5,
                          ),
                          const Gap(4),
                          Expanded(
                            child: AppText(
                              text: AppTranslationController.find.isENG
                                  ? checkNull(
                                      listArea[index]
                                          .addressModel
                                          ?.addressDetailModel
                                          ?.provinceEn,
                                    )
                                  : checkNull(
                                      listArea[index]
                                          .addressModel
                                          ?.addressDetailModel
                                          ?.provinceKh,
                                    ),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.whiteDarker,
                              enableResponsive: false,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _loadingWidget(int index) => AppCard(
    width: 125,
    margin: .only(
      left: index == 0 ? 10 : 0,
      right: index == listArea.length - 1 ? 10 : 3,
      top: 12,
      bottom: 15,
    ),
    child: const Column(
      mainAxisAlignment: .spaceBetween,
      crossAxisAlignment: .start,
      children: [
        AppSkeletonLoading(width: 125, height: 140),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              AppSkeletonLoading(width: 90, height: 15, radius: 6),
              SizedBox(height: 5),
              Row(
                children: [
                  AppSkeletonLoading(width: 15, height: 15, radius: 100),
                  SizedBox(width: 5),
                  AppSkeletonLoading(width: 50, height: 15, radius: 6),
                ],
              ),
              SizedBox(height: 5),
            ],
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/app/base/view_models/base_controller.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/core/network/network_status.dart';
import 'package:travel_project/features/category/models/category_model.dart';
import 'package:travel_project/shared/widgets/fail_widget/fail_widget.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/core/widgets/loader/app_skeleton_loading.dart';
import 'package:travel_project/features/category/views/widgets/category_widget.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class GridCategory extends StatelessWidget {
  const GridCategory({
    super.key,
    required this.homeController,
    required this.baseController,
    this.padding,
  });

  final HomeController homeController;
  final BaseController baseController;
  final EdgeInsets? padding;

  List<CategoryModel> get listDisplayCategory =>
      homeController.listCategoryModel.take(9).toList();

  @override
  Widget build(BuildContext context) {
    if (homeController.categoryState.isFailed) {
      return const SizedBox(height: 220, child: FailureWidget());
    }
    return GridView.builder(
      itemCount: homeController.categoryState.isLoading
          ? 10
          : listDisplayCategory.length + 1,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        mainAxisSpacing: homeController.categoryState.isLoading ? 4 : 0,
        crossAxisCount: 5,
        mainAxisExtent: 107,
        crossAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        if (homeController.categoryState.isLoading) {
          return _loadingCategoryWidget(
            ((MediaQuery.of(context).size.width / 5) - 33).abs(),
          );
        }
        final isMore = index == listDisplayCategory.length;

        if (isMore) return _buildMoreCategories(context);

        final categoryModel = listDisplayCategory[index];

        return CategoryWidget(
          categoryModel: categoryModel,
          onTap: () {
            GoRoutes(
              routeName: RouteName.categoryDetailScreen,
              arguments: {
                // province controller
                'currentProvinceModel':
                    homeController.provinceMatchesCurrentPosition,
                'selectedProvinceModel': homeController.selectedProvince,
                // category detail controller
                'category': categoryModel,
              },
            ).toNamed();
          },
        );
      },
    );
  }

  Widget _buildMoreCategories(BuildContext context) => GestureDetector(
    onTap: () {
      GoRoutes(routeName: RouteName.listAllCategoryScreen).toNamed();
    },
    child: Container(
      color: AppColors.transparent,
      alignment: .topCenter,
      child: Column(
        mainAxisSize: .min,
        mainAxisAlignment: .start,
        children: [
          Padding(
            padding: .only(top: 5, right: 5, left: 5),
            child: Image.asset(AssetImages.moreCategory, width: 53, height: 53),
          ),
          const Gap(7),
          Flexible(
            child: AppText(
              text: LocaleKeys.all,
              fontSize: 15,
              textAlign: .center,
              maxLine: 3,
              fontWeight: .w500,
              enableResponsive: false,
              color: Theme.brightnessOf(context) == .dark
                  ? AppColors.white.withValues(alpha: 0.7)
                  : AppColors.black.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _loadingCategoryWidget(double size) => Padding(
    padding: const .symmetric(horizontal: 4),
    child: Column(
      children: [
        const Gap(5),
        AppSquircleClipper(
          child: AppSkeletonLoading(width: size, height: size),
        ),
        const Gap(10),
        AppSkeletonLoading(width: size, height: 16, radius: 6),
        const Gap(12),
      ],
    ),
  );
}

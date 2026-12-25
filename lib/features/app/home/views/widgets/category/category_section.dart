import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/features/app/base/view_models/base_controller.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/features/app/home/views/widgets/category/grid_category.dart';
import 'package:travel_project/shared/widgets/others/horizontal_view_more_wrapper.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  BaseController get baseController =>
      Get.find<BaseController>(tag: appSessionTag);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: HomeStateID.category,
      tag: appSessionTag,
      builder: (con) {
        return Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: 125),
              child: HorizontalViewMoreWrapper(
                controller: con.indicatorController,
                offsetToArmed: 65,
                onViewMore: () {
                  GoRoutes(
                    routeName: RouteName.listAllCategoryScreen,
                  ).toNamed();
                },
                viewMoreWidget: Container(
                  padding: .only(left: 30),
                  width: 100,
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .end,
                    children: [
                      Transform.scale(
                        scale: 1.7,
                        child: Image.asset(
                          AssetImages.viewAllCategory,
                          fit: .cover,
                        ),
                      ),
                      Gap(10),
                      Center(
                        child: AppText(
                          text: 'View all\nCategory',
                          fontWeight: .w500,
                          fontSize: 12,
                          enableResponsive: false,
                          color: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.color
                              ?.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  scrollDirection: .horizontal,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    color: AppColors.transparent,
                    child: GridCategory(
                      homeController: con,
                      baseController: baseController,
                      padding: const .only(left: 10, right: 10, top: 20),
                    ),
                  ),
                ),
              ),
            ),
            const Gap(15),
            _TwoPillIndicator(controller: con.indicatorController),
          ],
        );
      },
    );
  }
}

class _TwoPillIndicator extends StatefulWidget {
  const _TwoPillIndicator({required this.controller})
    : spacing = 3,
      height = 5,
      inactiveWidth = 5,
      activeWidth = 20;

  final IndicatorController controller;
  final double activeWidth;
  final double inactiveWidth;
  final double height;
  final double spacing;

  @override
  State<_TwoPillIndicator> createState() => _TwoPillIndicatorState();
}

class _TwoPillIndicatorState extends State<_TwoPillIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _TwoPillIndicator old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    final loading = widget.controller.isLoading;
    if (loading && !_loop.isAnimating) {
      _loop.repeat(reverse: true);
    } else if (!loading && _loop.isAnimating) {
      _loop.animateTo(0, duration: const Duration(milliseconds: 200));
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base =
        Theme.of(context).textTheme.displayMedium?.color ?? Colors.black;
    final activeColor = base;
    final inactiveColor = base.withValues(alpha: 0.13);

    return AnimatedBuilder(
      animation: Listenable.merge([widget.controller, _loop]),
      builder: (context, _) {
        final raw = widget.controller.isLoading
            ? _loop.value
            : widget.controller.value.clamp(0.0, 1.0);
        final t = Curves.easeInOut.transform(raw);

        Widget pill(double progress) => Container(
          width: lerpDouble(widget.inactiveWidth, widget.activeWidth, progress),
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(inactiveColor, activeColor, progress),
            borderRadius: .circular(32),
          ),
        );

        return Row(
          mainAxisSize: .min,
          mainAxisAlignment: .center,
          spacing: widget.spacing,
          children: [
            pill(1 - t), // shrinks with progress
            pill(t), // grows with progress
          ],
        );
      },
    );
  }
}

double lerpDouble(double a, double b, double t) => a + (b - a) * t;

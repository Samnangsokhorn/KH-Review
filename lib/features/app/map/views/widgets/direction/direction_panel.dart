import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button.dart';
import 'package:travel_project/features/app/map/services/routing_service.dart';
import 'package:travel_project/features/app/map/view_models/ml_map_controller.dart';
import 'package:travel_project/features/app/map/views/widgets/map_action.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class DirectionPanel extends StatelessWidget {
  const DirectionPanel({super.key, required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!c.isDirection) return const SizedBox.shrink();
      final mode = c.travelMode.value;

      return Column(
        mainAxisSize: .min,
        crossAxisAlignment: .end,
        children: [
          Padding(
            padding: const .only(right: 10),
            child: MapAction(c: c, showOnlyCurrentLocation: true),
          ),
          Container(
            width: double.infinity,
            padding: .only(bottom: AppSize.sb + 10),
            decoration: BoxDecoration(
              color: Theme.of(context).bottomSheetTheme.backgroundColor,
              borderRadius: bottomSheetRadius,
            ),
            child: Column(
              mainAxisSize: .min,
              children: [
                const BottomSheetIndicator(),
                Padding(
                  padding: const .fromLTRB(15, 6, 15, 10),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      AppText(
                        text: mode.label,
                        fontSize: 15,
                        fontWeight: .w600,
                      ),
                      GestureDetector(
                        onTap: c.closeDirection,
                        child: Container(
                          padding: const .all(4),
                          decoration: const BoxDecoration(
                            shape: .circle,
                            color: AppColors.whiteF2,
                          ),
                          child: const SvgWidget(
                            svg: AssetSVG.cancel,
                            color: AppColors.black,
                            width: 20,
                            height: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 0,
                  color:
                      Theme.of(context).textTheme.displayMedium?.color
                          ?.withValues(alpha: 0.12) ??
                      AppColors.black.withValues(alpha: 0.12),
                ),
                Padding(
                  padding: const .fromLTRB(15, 12, 15, 12),
                  child: Row(
                    children: [
                      for (final m in TravelMode.values)
                        Expanded(
                          child: _ModeTab(
                            mode: m,
                            selected: m == mode,
                            onTap: () => c.setTravelMode(m),
                          ),
                        ),
                    ],
                  ),
                ),
                _RouteCard(c: c),
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 14, 15, 0),
                  child: Row(
                    children: [
                      _CircleBtn(
                        onTap: c.openInGoogleMaps,
                        icon: AssetSVG.pinMap,
                      ),
                      const SizedBox(width: 10),
                      _CircleBtn(
                        onTap: c.canCall ? c.callPlace : null,
                        icon: AssetSVG.call1,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _GoButton(c: c)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.mode,
    required this.selected,
    required this.onTap,
  });
  final TravelMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: selected ? 72 : 40,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            mode.icon,
            size: 20,
            color: selected
                ? Colors.white
                : Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}

/// Route picker: horizontal list of route cards (best first), or a status
/// box (loading / error / transit).
class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) => Obx(() => _body(context));

  Widget _body(BuildContext context) {
    final err = c.routeError.value;
    final list = c.routes.toList();
    final sel = c.selectedRoute.value;

    if (c.loadingRoute.value || (list.isEmpty && err == null)) {
      return Container(
        width: .infinity,
        height: 80,
        margin: const .symmetric(horizontal: 15),
        alignment: .center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Theme.of(
            context,
          ).textTheme.displayMedium?.color?.withValues(alpha: 0.03),
        ),
        child: SizedBox(width: 24, height: 24, child: AppLoading()),
      );
    }

    if (!c.loadingRoute.value && err == null && list.isNotEmpty) {
      final w = MediaQuery.of(context).size.width;
      final single = list.length == 1;
      final itemW = single ? w - 30 : (w - 30) * 0.42;
      return SizedBox(
        height: 80,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const .symmetric(horizontal: 15),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => _RouteItem(
            route: list[i],
            index: i,
            selected: i == sel,
            width: itemW,
            onTap: () => c.selectRoute(i),
          ),
        ),
      );
    }

    Widget child;
    if (err != null) {
      child = GestureDetector(
        onTap: c.loadRoute,
        child: _msg(context, err, 'Tap to retry'),
      );
    } else {
      child = const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary, width: 1),
      ),
      child: child,
    );
  }

  Widget _msg(BuildContext context, String a, String b) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppText(
        text: a,
        textAlign: .center,
        fontSize: 13,
        color: AppColors.primary,
      ),
      const SizedBox(height: 2),
      AppText(text: b, fontSize: 11, color: AppColors.primary),
    ],
  );
}

class _RouteItem extends StatelessWidget {
  const _RouteItem({
    required this.route,
    required this.index,
    required this.selected,
    required this.width,
    required this.onTap,
  });
  final RouteInfo route;
  final int index;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dur = route.durationText.replaceAll(' ', '');
    final textColor =
        Theme.of(context).textTheme.displayMedium?.color ?? Colors.black;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.04)
              : Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              text: dur,
              fontSize: 18,
              fontWeight: .w500,
              color: selected ? AppColors.primary : textColor,
              enableElipsis: false,
            ),
            const Gap(2),
            AppText(
              text: route.distanceText,
              fontSize: 12,
              color: selected
                  ? AppColors.primary
                  : Theme.of(
                      context,
                    ).textTheme.displayMedium?.color?.withValues(alpha: 0.7),
              enableResponsive: false,
            ),
            const SizedBox(height: 2),
            Text(
              index == 0 ? 'Recommended' : 'Route ${index + 1}',
              style: TextStyle(
                color: selected
                    ? AppColors.primary
                    : Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});
  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          padding: .all(12),
          decoration: BoxDecoration(
            shape: .circle,
            border: .all(
              width: 0.7,
              color:
                  Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.25) ??
                  AppColors.black.withValues(alpha: 0.25),
            ),
          ),
          child: SvgWidget(svg: icon),
        ),
      ),
    );
  }
}

class _GoButton extends StatelessWidget {
  const _GoButton({required this.c});
  final MlMapController c;

  @override
  Widget build(BuildContext context) => Obx(() => _body(context));

  Widget _body(BuildContext context) {
    final ready = (c.route.value != null && !c.loadingRoute.value);
    return AppGradientButton(
      text: 'Go',
      onTap: ready ? c.go : null,
      backgroundColor: const LinearGradient(
        begin: .bottomLeft,
        end: .topRight,
        colors: [AppColors.primary, Color.fromARGB(255, 56, 199, 201)],
      ),

      height: 48,
      radius: 30,
    );
  }
}

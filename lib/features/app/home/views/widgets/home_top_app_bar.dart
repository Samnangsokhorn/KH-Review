import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/widgets/toast/app_toast.dart';
import 'package:travel_project/features/app/home/view_models/home_controller.dart';
import 'package:travel_project/features/province/models/province_model.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/services/authentication_service.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class HomeTopAppBar extends StatefulWidget implements PreferredSizeWidget {
  const HomeTopAppBar({super.key});

  @override
  State<HomeTopAppBar> createState() => _HomeTopAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HomeTopAppBarState extends State<HomeTopAppBar> {
  final _expandedHeight = 113.0;

  // Width of the province widget; 0 until first measured.
  final _provinceWidth = ValueNotifier<double>(0);

  @override
  void dispose() {
    _provinceWidth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.brightnessOf(context) == Brightness.dark;
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      leadingWidth: 300,
      expandedHeight: _expandedHeight,
      leading: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const .symmetric(horizontal: 15),
          child: Image.asset(
            width: 130,
            isDark
                ? AssetImages.appLogoNameForDark
                : AssetImages.appLogoNameForLight,
          ),
        ),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (_, constraints) {
          bool hide =
              constraints.maxHeight >
              MediaQuery.of(context).viewPadding.top + kToolbarHeight;
          final value =
              constraints.maxHeight /
              (MediaQuery.of(context).viewPadding.top + _expandedHeight);
          return FlexibleSpaceBar(
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: hide
                  ? const SizedBox.shrink()
                  : Row(
                      mainAxisAlignment: .end,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            await FirebaseMessaging.instance.register();
                            FirebaseMessaging.instance.onRegistered.listen((
                              v,
                            ) async {
                              await Clipboard.setData(ClipboardData(text: v));
                              AppToast.show('Token : $v');
                            });
                          },
                          child: SvgWidget(
                            svg: AssetSVG.scan,
                            width: 23,
                            height: 23,
                            color: Theme.of(
                              context,
                            ).appBarTheme.foregroundColor,
                          ),
                        ),
                        const Gap(17),
                        GestureDetector(
                          onTap: () {
                            GoRoutes(
                              routeName: RouteName.searchSuggestionScreen,
                            ).toNamed();
                          },
                          child: SvgWidget(
                            svg: AssetSVG.search,
                            width: 26,
                            height: 26,
                            color: Theme.of(
                              context,
                            ).appBarTheme.foregroundColor,
                          ),
                        ),
                        ValueListenableBuilder<double>(
                          valueListenable: _provinceWidth,
                          builder: (_, w, __) => Gap(w + 15),
                        ),
                      ],
                    ),
            ),
            background: GetBuilder<HomeController>(
              id: HomeStateID.homeHeader,
              tag: appSessionTag,
              builder: (con) {
                final provinceThemeUrl = Theme.brightnessOf(context) == .dark
                    ? checkNull(con.selectedProvince?.theme?.dark?.url)
                    : checkNull(con.selectedProvince?.theme?.light?.url);
                final eventUrl = con.listEventsBackground.isEmpty
                    ? ''
                    : Theme.brightnessOf(context) == .dark
                    ? checkNull(
                        con.listEventsBackground[0].wallpaper?.dark?.url,
                      )
                    : checkNull(
                        con.listEventsBackground[0].wallpaper?.dark?.url,
                      );
                final opacity = value >= 0.95
                    ? value
                    : (value / 3).clamp(0, 1).toDouble();
                return Stack(
                  alignment: .bottomCenter,
                  children: [
                    if (provinceThemeUrl.isNotEmpty)
                      Positioned.fill(
                        child: Padding(
                          padding: const .only(bottom: 20),
                          child: CustomCachedImage(
                            image: provinceThemeUrl,
                            fit: .cover,
                          ),
                        ),
                      ),
                    if (eventUrl.isNotEmpty)
                      Positioned.fill(
                        child: Padding(
                          padding: const .only(bottom: 20),
                          child: CustomCachedImage(
                            image: eventUrl,
                            fit: .cover,
                          ),
                        ),
                      ),
                    Transform.translate(
                      offset: Offset(
                        0,
                        -((_expandedHeight + 17) *
                            (1 - value).clamp(0, 1).toDouble()),
                      ),
                      child: AnimatedOpacity(
                        opacity: opacity,
                        duration: Duration(milliseconds: 300),
                        child: GestureDetector(
                          onTap: () {
                            GoRoutes(
                              routeName: RouteName.searchSuggestionScreen,
                            ).toNamed();
                          },
                          child: Container(
                            height: 45,
                            margin: const .symmetric(horizontal: 15),
                            padding: const .symmetric(horizontal: 13),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: .circular(65),
                              border: .all(
                                width: 0.8,
                                color: AppColors.blueDarker.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const SvgWidget(svg: AssetSVG.scan),
                                const VerticalDivider(
                                  color: AppColors.black,
                                  indent: 13,
                                  endIndent: 13,
                                  width: 20,
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      AppText(
                                        text: LocaleKeys.searchPlace,
                                        enableResponsive: false,
                                        color: HexColor.fromHex(
                                          '#001022',
                                        ).withValues(alpha: 0.5),
                                        fontSize: 16,
                                      ),
                                      const Gap(8),
                                      Container(
                                        padding: const .all(2),
                                        decoration: BoxDecoration(
                                          borderRadius: .circular(3),
                                          gradient: LinearGradient(
                                            colors: [
                                              HexColor.fromHex('#FB3100'),
                                              HexColor.fromHex('#FE613C'),
                                            ],
                                          ),
                                        ),
                                        child: AppText(
                                          text: LocaleKeys.twentyFiveProvince,
                                          enableResponsive: false,
                                          fontSize: 12,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SvgWidget(
                                  svg: AssetSVG.search,
                                  color: HexColor.fromHex('#072E59'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
      actions: [
        _MeasureSize(
          onChange: (s) => _provinceWidth.value = s.width,
          child: const _ProvinceWidget(),
        ),
      ],
    );
  }
}

class _ProvinceWidget extends StatelessWidget {
  const _ProvinceWidget();

  String get currenSessionTag =>
      AuthenticationService.instance.currentSessionTag;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: HomeStateID.homeHeader,
      tag: currenSessionTag,
      builder: (controller) {
        return GestureDetector(
          onTap: () async {
            if (controller.provinceMatchesCurrentPosition == null) {
              return;
            }
            final province = controller.provinceMatchesCurrentPosition?.toMap();
            final result = await GoRoutes(
              routeName: RouteName.searchProvinceScreen,
              arguments: {'currentProvince': province},
            ).toNamed();
            if (result != null && result is ProvinceModel) {
              controller.selectProvinceAndRefreshContent(result);
            }
          },
          child: Container(
            color: AppColors.transparent,
            margin: const EdgeInsets.only(right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgWidget(
                  svg: AssetSVG.location2,
                  width: 12,
                  color: Theme.of(context).appBarTheme.foregroundColor,
                ),
                const Gap(5),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: AppSize.appWidth * 0.35,
                  ),
                  child: AppText(
                    text: AppTranslationController.find.isENG
                        ? checkNull(controller.selectedProvince?.provinceEn)
                        : checkNull(controller.selectedProvince?.provinceKh),
                    fontWeight: .w600,
                    enableResponsive: false,
                    fontSize: 18,
                    color: Theme.of(context).appBarTheme.foregroundColor,
                  ),
                ),
                const Gap(3),
                SvgWidget(
                  svg: AssetSVG.arrowDown,
                  color: Theme.of(context).appBarTheme.foregroundColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMeasureSize renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;
  Size? _old;

  @override
  void performLayout() {
    super.performLayout();
    final newSize = child?.size ?? Size.zero;
    if (newSize == _old) return;
    _old = newSize;
    // Can't notify during layout, so defer to after the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(newSize));
  }
}

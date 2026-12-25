import 'package:get/get.dart';
import '../../explore.dart';

class ExploreAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ExploreAppBar({super.key});

  String get currenSessionTag =>
      AuthenticationService.instance.currentSessionTag;

  ExploreController get controller =>
      Get.find<ExploreController>(tag: currenSessionTag);

  @override
  Widget build(BuildContext context) {
    return AppAppBar(
      isBlur: true,
      title: AppBarTitleText(title: LocaleKeys.explore),
      automaticallyImplyLeading: false,
      leading: const SizedBox.shrink(),
      leadingWidth: 10,
      centerTitle: false,
      actions: [
        GestureDetector(
          onTap: () {
            GoRoutes(routeName: RouteName.searchSuggestionScreen).toNamed();
          },
          child: SvgWidget(
            svg: AssetSVG.search,
            width: 26,
            height: 26,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
        const Gap(20),
        GetBuilder<ExploreController>(
          tag: currenSessionTag,
          builder: (controller) => GestureDetector(
            onTap: () async {
              final province = controller.provinceMatchesCurrentPosition
                  ?.toMap();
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
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

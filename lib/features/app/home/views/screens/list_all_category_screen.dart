import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/pref_keys.dart';
import '../../home.dart';

class GroupedCategory {
  final CategoryGroup? group; // null = ungrouped
  final List<CategoryModel> items;
  GroupedCategory(this.group, this.items);
}

class ListAllCategoryScreen extends StatefulWidget {
  const ListAllCategoryScreen({super.key});

  @override
  State<ListAllCategoryScreen> createState() => _ListAllCategoryScreenState();
}

class _ListAllCategoryScreenState extends State<ListAllCategoryScreen> {
  HomeController get homeController =>
      Get.find<HomeController>(tag: appSessionTag);

  BaseController get baseController =>
      Get.find<BaseController>(tag: appSessionTag);

  List<CategoryModel> get hintHomeCatories =>
      homeController.listCategoryModel.take(3).toList();

  List<GroupedCategory> get groupedCategories {
    final Map<String?, List<CategoryModel>> map = {};

    for (final c in homeController.listCategoryModel) {
      map.putIfAbsent(c.categoryGroup?.id, () => []).add(c);
    }

    final result = map.entries.map((e) {
      return GroupedCategory(e.value.first.categoryGroup, e.value);
    }).toList();

    // sort by orderNumber, ungrouped last
    result.sort((a, b) {
      if (a.group == null) return 1;
      if (b.group == null) return -1;
      return (a.group!.orderNumber ?? -1).compareTo(b.group!.orderNumber ?? -1);
    });

    return result;
  }

  bool showToolTip = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final pref = SharedPreferencesAsync();
    showToolTip = await pref.getBool(PrefKeys.showCategoryToolTip) ?? true;
    await pref.setBool(PrefKeys.showCategoryToolTip, false);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: .topRight,
      children: [
        AppScaffold(
          appBar: AppAppBar(
            title: const AppBarTitleText(title: LocaleKeys.allCategories),
            centerTitle: false,
            actions: [
              GestureDetector(
                onTap: () async {
                  final result =
                      await GoRoutes(
                            routeName: RouteName.editCategoryScreen,
                            arguments: {
                              'listCategory': homeController.listCategoryModel,
                            },
                          ).toNamed()
                          as List<CategoryModel>?;
                  if (result != null) {
                    homeController.listCategoryModel = result;
                    homeController.update([HomeStateID.category]);
                  }
                },
                child: Container(
                  height: 53,
                  margin: const .all(10),
                  padding: const .symmetric(horizontal: 12),
                  constraints: BoxConstraints(maxWidth: 230),
                  decoration: BoxDecoration(
                    border: .all(color: AppColors.blue.withValues(alpha: 0.3)),
                    borderRadius: .circular(16),
                  ),
                  child: GetBuilder<HomeController>(
                    tag: appSessionTag,
                    id: HomeStateID.category,
                    builder: (con) => Row(
                      spacing: 4,
                      mainAxisSize: .min,
                      crossAxisAlignment: .center,
                      children: [
                        const SvgWidget(
                          svg: AssetSVG.chatEdit,
                          color: AppColors.blue,
                          width: 15,
                          height: 15,
                        ),
                        Flexible(
                          child: const AppText(
                            text: 'Edit Home',
                            color: AppColors.blue,
                            fontSize: 13,
                            fontWeight: .w500,
                            enableResponsive: false,
                          ),
                        ),
                        const Gap(5),
                        ...hintHomeCatories.map(
                          (c) => CustomCachedImage(
                            image: checkNull(c.icon3d?.original),
                            width: 20,
                            height: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Stack(
            alignment: .topRight,
            children: [
              CustomScrollView(
                slivers: [
                  for (final c in groupedCategories.indexed)
                    if (c.$2.items.isNotEmpty) ...[
                      if (c.$2.group != null)
                        SliverPadding(
                          padding: const .all(10.0),
                          sliver: SliverToBoxAdapter(
                            child: AppText(
                              text: AppTranslationController.find.isENG
                                  ? checkNull(c.$2.group?.nameEn)
                                  : checkNull(c.$2.group?.nameKh),
                              fontWeight: .w500,
                            ),
                          ),
                        ),
                      const SliverGap(5),
                      SliverPadding(
                        padding: const .symmetric(horizontal: 10),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisSpacing: 8,
                                crossAxisCount: 5,
                                mainAxisExtent: 107,
                              ),
                          itemCount: c.$2.items.length,
                          itemBuilder: (context, index) {
                            final categoryModel = c.$2.items[index];
                            return CategoryWidget(
                              categoryModel: categoryModel,
                              onTap: () {
                                GoRoutes(
                                  routeName: RouteName.categoryDetailScreen,
                                  arguments: {
                                    // province controller
                                    'currentProvinceModel': homeController
                                        .provinceMatchesCurrentPosition,
                                    'selectedProvinceModel':
                                        homeController.selectedProvince,
                                    // category detail controller
                                    'category': categoryModel,
                                  },
                                ).toNamed();
                              },
                            );
                          },
                        ),
                      ),
                      if (groupedCategories.length > 1 &&
                          c.$1 != (groupedCategories.length - 1))
                        const SliverToBoxAdapter(child: Divider(height: 30)),
                    ],
                  SliverGap(MediaQuery.of(context).viewPadding.bottom),
                ],
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: Duration(milliseconds: 300),
          child: showToolTip
              ? Padding(
                  padding: .only(
                    top: MediaQuery.viewPaddingOf(context).top + 50,
                  ),
                  child:
                      _HomeAccessTooltip(
                            key: ValueKey('show-tool-tip'),
                            onClose: () {
                              setState(() {
                                showToolTip = false;
                              });
                            },
                          )
                          .animate(
                            delay: Duration(milliseconds: 1000),
                            effects: [
                              Effect(
                                curve: Curves.fastOutSlowIn,
                                duration: Duration(milliseconds: 600),
                              ),
                            ],
                          )
                          .slideY(begin: -3, end: 0),
                )
              : const SizedBox.shrink(key: ValueKey('hide-tool-tip')),
        ),
      ],
    );
  }
}

class _HomeAccessTooltip extends StatelessWidget {
  const _HomeAccessTooltip({super.key, this.onClose});

  final VoidCallback? onClose;

  static const Color _closeBg = Color(0xFFB9B9BE);

  static const double _arrowOffset = 80;

  @override
  Widget build(BuildContext context) {
    final scaffold = Theme.of(context).scaffoldBackgroundColor;
    final cardShadow =
        Theme.of(context).cardTheme.shadowColor ?? AppColors.black;
    return Padding(
      padding: const .only(right: 10, top: 2, left: 10),
      child: Stack(
        alignment: .topRight,
        children: [
          Container(
            margin: .only(top: 8),
            padding: const .fromLTRB(20, 12, 10, 12),
            decoration: BoxDecoration(
              color: scaffold,
              borderRadius: .circular(10),
              boxShadow: [
                BoxShadow(
                  color: cardShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: AppText(
                    text: 'you can edit your home access here',
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: .w400,
                    enableResponsive: false,
                  ),
                ),
                const SizedBox(height: 20, child: VerticalDivider()),
                GestureDetector(
                  onTap: onClose,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 22,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: _closeBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 15, color: scaffold),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 8,
            width: 16,
            margin: .only(right: _arrowOffset),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: cardShadow,
                  blurRadius: 14,
                  spreadRadius: 3,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
          ),
          Container(
            height: 8,
            width: 16,
            margin: .only(right: _arrowOffset),
            child: CustomPaint(
              size: const Size(16, 8),
              painter: _ArrowPainter(Theme.of(context).scaffoldBackgroundColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, 0)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) => old.color != color;
}

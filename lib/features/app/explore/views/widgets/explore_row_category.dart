import '../../explore.dart';

class ExploreRowCategory extends StatelessWidget {
  const ExploreRowCategory({
    super.key,
    required this.tabController,
    required this.listCategory,
    this.selectedCategory,
    this.onSelected,
  });

  final TabController tabController;
  final List<CategoryModel> listCategory;
  final CategoryModel? selectedCategory;
  final void Function(CategoryModel categoryModel)? onSelected;

  // String _icon(int index) => checkNull(listCategory[index].icon2d?.original);

  String _label(int index) => AppTranslationController.find.isENG
      ? checkNull(listCategory[index].categoryEn)
      : checkNull(listCategory[index].categoryKh);

  bool _isSelected(CategoryModel categoryModel) {
    return selectedCategory?.categoryID == checkNull(categoryModel.categoryID);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: TabBar(
        isScrollable: true,
        controller: tabController,
        indicator: BoxDecoration(),
        indicatorPadding: .zero,
        padding: .symmetric(horizontal: 5),
        labelPadding: .symmetric(horizontal: 5),
        onTap: (index) {
          if (_isSelected(listCategory[index])) return;
          onSelected?.call(listCategory[index]);
        },
        tabs: List.generate(
          listCategory.length,
          (index) => Tab(
            height: 35,
            child: Container(
              padding: .symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _isSelected(listCategory[index])
                    ? AppColors.primary
                    : AppColors.lightBlue,
                borderRadius: .circular(80),
              ),
              child: Row(
                children: [
                  // Padding(
                  //   padding: const .all(5.0),
                  //   child: CustomCachedImage(image: _icon(index), width: 15),
                  // ),
                  AppText(
                    text: _label(index),
                    enableResponsive: false,
                    color: _isSelected(listCategory[index])
                        ? AppColors.white
                        : HexColor.fromHex('#282F37'),
                    fontWeight: .w500,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

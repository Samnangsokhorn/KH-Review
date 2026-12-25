import '../../map.dart';

class MapSearchScreen extends GetView<MapSearchController> {
  const MapSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackTextFieldWidget(
              controller: controller.searchController,
              onChanged: (v) => controller.onChanged(),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Obx(
                  () => AnimatedSwitcher(
                    duration: Duration(milliseconds: 300),
                    switchInCurve: Curves.easeIn,
                    switchOutCurve: Curves.easeIn,
                    child: switch (controller.hasText.value) {
                      true => searchedState(controller),
                      _ => Column(
                        children: [
                          _buildBlockCard(title: 'Recent Searches'),
                          _buildBlockCard(
                            title: 'Top searches',
                            showClear: false,
                            isFilledChildCard: false,
                          ),
                          _buildBlockCard(
                            title: 'Trending Destinations',
                            showClear: false,
                            isFilledChildCard: false,
                          ),
                          _buildBlockCard(
                            title: 'News',
                            showClear: false,
                            isFilledChildCard: false,
                          ),
                          _buildBlockCard(
                            title: 'Top nearby Destinations',
                            showClear: false,
                            isFilledChildCard: false,
                          ),
                        ],
                      ),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget searchedState(MapSearchController con) => ListView.separated(
    physics: NeverScrollableScrollPhysics(),
    shrinkWrap: true,
    itemCount: 20,
    itemBuilder: (context, index) {
      return Padding(
        padding: const .symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.location_on).marginSymmetric(horizontal: 10),
            Expanded(
              child: GetBuilder<MapSearchController>(
                builder: (_) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SubstringHighlight(
                        caseSensitive: false,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textStyleHighlight: AppTextStyle(
                          color: AppColors.blue,
                          fontSize: getResponsive(12),
                          fontWeight: FontWeight.w700,
                        ),
                        terms: con.terms,
                        text: 'Koh Sdach',
                        textAlign: TextAlign.right,
                        textStyle: AppTextStyle(
                          color: AppColors.black,
                          fontSize: getResponsive(12),
                        ),
                        words: false,
                      ),
                      SubstringHighlight(
                        caseSensitive: false,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textStyleHighlight: AppTextStyle(
                          color: AppColors.blue,
                          fontSize: getResponsive(11),
                          fontWeight: FontWeight.w700,
                        ),
                        terms: con.terms,
                        text: 'Kiri Sakor, Koh Kong Province, Cambodia',
                        textAlign: TextAlign.right,
                        textStyle: AppTextStyle(
                          color: AppColors.whiteDarker,
                          fontSize: getResponsive(11),
                        ),
                        words: false,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
    separatorBuilder: (context, index) {
      return Divider(
        height: 0,
        color: AppColors.whiteDarker,
      ).marginOnly(left: 45, right: 15);
    },
  );

  static Widget _buildBlockCard({
    required String title,
    bool showClear = true,
    bool isFilledChildCard = true,
  }) => AppCard(
    margin: const .all(10.0),
    padding: const .symmetric(horizontal: 10, vertical: 6),
    radius: 11,
    width: .infinity,
    child: Column(
      crossAxisAlignment: .start,
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            AppText(text: title, fontWeight: .w700, fontSize: 16),
            showClear
                ? TextButton(
                    onPressed: () {},
                    child: AppText(text: 'Clear', color: AppColors.blueDarker),
                  )
                : SizedBox(height: 40, width: 20),
          ],
        ),
        Wrap(
          spacing: 10,
          children: List.generate(
            10,
            (index) => isFilledChildCard
                ? Chip(
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    label: AppText(
                      text: 'Angkor wat',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppColors.whiteDarker,
                    ),
                    color: WidgetStateProperty.all(AppColors.white),
                    backgroundColor: AppColors.whiteF8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                : Chip(
                    label: AppText(
                      text: 'Angkor wat',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    color: WidgetStateProperty.all(AppColors.white),
                    backgroundColor: AppColors.white,
                    side: BorderSide(color: HexColor.fromHex('#E5EEFD')),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
          ),
        ),
      ],
    ),
  );
}

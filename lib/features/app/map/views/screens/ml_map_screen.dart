import '../../map.dart';

class MlMapScreen extends StatelessWidget {
  const MlMapScreen({super.key});

  String get currenSessionTag =>
      AuthenticationService.instance.currentSessionTag;

  HomeController get homeController =>
      Get.find<HomeController>(tag: currenSessionTag);

  MlMapController get c => Get.find<MlMapController>(tag: currenSessionTag);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: MapHeader(c: c),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Obx(
            () => MapLibreMap(
              styleString: c.style.url,
              initialCameraPosition: MlMapController.initialCamera,
              onMapCreated: c.onMapCreated,
              onStyleLoadedCallback: c.onStyleLoaded,
              onCameraIdle: c.onCameraIdle,
              onMapClick: c.onMapClick,
              onCameraMove: c.onCameraMove,
              trackCameraPosition: true,
              myLocationEnabled: !c.isLive,
              compassEnabled: false,
            ),
          ),
          _loadingMarkerLayer(context),
          _actionLayer(context),
          Positioned(top: 0, left: 0, right: 0, child: DirectionHeader(c: c)),
          Positioned(left: 0, right: 0, bottom: 0, child: DirectionPanel(c: c)),
          Positioned(top: 0, left: 0, right: 0, child: LiveHeader(c: c)),
          Positioned(left: 0, right: 0, bottom: 0, child: LivePanel(c: c)),
          // Offstage keeps the sheet + its controller alive while hidden.
          Obx(
            () => Offstage(
              offstage: c.isRouting,
              child: SafeArea(
                bottom: false,
                child: DraggableScrollableSheet(
                  controller: c.sheetController,
                  initialChildSize: 0.25,
                  minChildSize: 0.25,
                  maxChildSize: 1,
                  snap: true,
                  snapSizes: const [0.25, 0.65, 1],
                  builder: (_, controller) => Obx(() {
                    return Stack(
                      children: [
                        if (c.mode == .savePlace)
                          Align(
                            alignment: .topEnd,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                end: c.toggleAction.value ? 10 : -60,
                              ),
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.fastOutSlowIn,
                              builder: (context, value, child) {
                                return Transform.translate(
                                  offset: Offset(0, value),
                                  child: child,
                                );
                              },
                              child: Padding(
                                padding: const .only(right: 10),
                                child: MapAction(
                                  c: c,
                                  showOnlyCurrentLocation: true,
                                ),
                              ),
                            ),
                          ),
                        ClipRRect(
                          borderRadius: bottomSheetRadius,
                          child: Container(
                            color: Theme.of(
                              context,
                            ).bottomSheetTheme.backgroundColor,
                            child: Column(
                              crossAxisAlignment: .end,
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).bottomSheetTheme.backgroundColor,
                                      borderRadius: bottomSheetRadius,
                                    ),
                                    child: CustomScrollView(
                                      controller: controller,
                                      slivers: [
                                        SliverStickyHeader(
                                          sticky: true,
                                          header: Column(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .bottomSheetTheme
                                                      .backgroundColor,
                                                  borderRadius:
                                                      bottomSheetRadius,
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      bottomSheetRadius,
                                                  child: Column(
                                                    crossAxisAlignment: .start,
                                                    children: [
                                                      const Center(
                                                        child:
                                                            BottomSheetIndicator(),
                                                      ),
                                                      if (c.mode == .explore)
                                                        SizedBox(
                                                          height: 45,
                                                          child: ListView.separated(
                                                            scrollDirection:
                                                                .horizontal,
                                                            padding:
                                                                const .symmetric(
                                                                  horizontal:
                                                                      12,
                                                                  vertical: 5,
                                                                ),
                                                            itemCount: 5,
                                                            separatorBuilder:
                                                                (_, __) =>
                                                                    const SizedBox(
                                                                      width: 8,
                                                                    ),
                                                            itemBuilder: (_, __) =>
                                                                const _FilterPill(
                                                                  label:
                                                                      'Filters',
                                                                ),
                                                          ),
                                                        )
                                                      else if (c.mode ==
                                                          .placeDetail) ...[
                                                        const Gap(10),
                                                        Padding(
                                                          padding:
                                                              const .symmetric(
                                                                horizontal: 10,
                                                              ),
                                                          child: Row(
                                                            children: [
                                                              const Expanded(
                                                                child: Row(
                                                                  mainAxisSize:
                                                                      MainAxisSize
                                                                          .min,
                                                                  children: [
                                                                    AppText(
                                                                      text:
                                                                          'Sushi Honda Japanese Restaurant',
                                                                      fontWeight:
                                                                          .w500,
                                                                      fontSize:
                                                                          13,
                                                                    ),
                                                                    SizedBox(
                                                                      width: 8,
                                                                    ),
                                                                    Icon(
                                                                      Icons
                                                                          .arrow_forward_ios,
                                                                      size: 16,
                                                                      color: AppColors
                                                                          .whiteDarker,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              GestureDetector(
                                                                onTap: () {
                                                                  c.deselectPlace();
                                                                  c.openExplore();
                                                                },
                                                                child: Container(
                                                                  padding:
                                                                      const .all(
                                                                        4,
                                                                      ),
                                                                  decoration: const BoxDecoration(
                                                                    shape:
                                                                        .circle,
                                                                    color: AppColors
                                                                        .whiteF2,
                                                                  ),
                                                                  child: const SvgWidget(
                                                                    svg: AssetSVG
                                                                        .cancel,
                                                                    color: AppColors
                                                                        .black,
                                                                    width: 20,
                                                                    height: 20,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const .symmetric(
                                                                horizontal: 10,
                                                              ),
                                                          child: AppText(
                                                            text:
                                                                'Sushi Honda Japanese Restaurant',
                                                            color: Get
                                                                .theme
                                                                .textTheme
                                                                .displayMedium
                                                                ?.color
                                                                ?.withValues(
                                                                  alpha: 0.45,
                                                                ),
                                                            fontSize: 10,
                                                            fontWeight: .w500,
                                                          ),
                                                        ),
                                                        const Gap(10),
                                                      ] else if (c.mode ==
                                                          .savePlace) ...[
                                                        const Gap(10),
                                                        Padding(
                                                          padding:
                                                              const .symmetric(
                                                                horizontal: 10,
                                                              ),
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                .spaceBetween,
                                                            children: [
                                                              const AppText(
                                                                text:
                                                                    'Save Places',
                                                                fontWeight:
                                                                    .w500,
                                                                fontSize: 13,
                                                              ),
                                                              GestureDetector(
                                                                onTap: () {
                                                                  c.openExplore();
                                                                },
                                                                child: Container(
                                                                  padding:
                                                                      const .all(
                                                                        4,
                                                                      ),
                                                                  decoration: const BoxDecoration(
                                                                    shape:
                                                                        .circle,
                                                                    color: AppColors
                                                                        .whiteF2,
                                                                  ),
                                                                  child: const SvgWidget(
                                                                    svg: AssetSVG
                                                                        .cancel,
                                                                    color: AppColors
                                                                        .black,
                                                                    width: 20,
                                                                    height: 20,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        const Gap(10),
                                                        SizedBox(
                                                          height: 37,
                                                          child: DefaultTabController(
                                                            length: 4,
                                                            child: TabRoundedIndicatorWidget(
                                                              padding:
                                                                  const .symmetric(
                                                                    horizontal:
                                                                        10,
                                                                  ),
                                                              labelRightPadding:
                                                                  20,
                                                              children: [
                                                                ExtendedTab(
                                                                  label:
                                                                      '${LocaleKeys.all.tr} (18)',
                                                                ),
                                                                ExtendedTab(
                                                                  label:
                                                                      'កន្លែងដើរ (8)',
                                                                ),
                                                                ExtendedTab(
                                                                  label:
                                                                      'កន្លែងស្នាក់ (5)',
                                                                ),
                                                                ExtendedTab(
                                                                  label:
                                                                      'កន្លែងញុំាអី (5)',
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          sliver: switch (c.mode) {
                                            .explore => SliverList.separated(
                                              separatorBuilder:
                                                  (context, index) =>
                                                      const Gap(10),
                                              itemCount: homeController
                                                  .listRecommendPlaces
                                                  .length,
                                              itemBuilder: (_, i) =>
                                                  MapPlaceCard(
                                                    margin: const .symmetric(
                                                      horizontal: 10,
                                                    ),
                                                    placeModel: homeController
                                                        .listRecommendPlaces[i],
                                                  ),
                                            ),
                                            .placeDetail => _placeDetailContent(
                                              context,
                                            ),
                                            .savePlace => SliverPadding(
                                              padding: .only(
                                                top: 10,
                                                bottom:
                                                    MediaQuery.of(
                                                      context,
                                                    ).viewPadding.bottom +
                                                    kToolbarHeight * 2,
                                              ),
                                              sliver: SliverList.builder(
                                                itemCount: homeController
                                                    .listRecommendPlaces
                                                    .length,
                                                itemBuilder: (context, index) =>
                                                    VerticalPlaceCard(
                                                      placeModel: homeController
                                                          .listRecommendPlaces[index],
                                                    ),
                                              ),
                                            ),
                                            // direction / live have their own widgets, drawn outside
                                            // this sheet
                                            .direction =>
                                              const SliverToBoxAdapter(
                                                child: SizedBox.shrink(),
                                              ),
                                            .live => const SliverToBoxAdapter(
                                              child: SizedBox.shrink(),
                                            ),
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: c.mode == .placeDetail
                                        ? 0
                                        : MediaQuery.of(
                                                context,
                                              ).viewPadding.bottom +
                                              (kBottomNavigationBarHeight * 2),
                                  ),
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.fastOutSlowIn,
                                  builder: (context, value, child) {
                                    return Transform.translate(
                                      offset: Offset(0, value),
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    alignment: .bottomCenter,
                                    color: Theme.of(
                                      context,
                                    ).scaffoldBackgroundColor,
                                    child: BottomBarWidget(
                                      placeDetailModel: PlaceDetailModel(),
                                      onLaunchToExternalMap: () {
                                        c.openDirection();
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingMarkerLayer(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).viewPadding.top + kToolbarHeight + 60,
      width: MediaQuery.of(context).size.width,
      child: IgnorePointer(
        ignoring: true,
        child: Align(
          alignment: .topCenter,
          child: Obx(() {
            if (c.syncing.value) {
              return Center(
                child: BlurWrapper(
                  child: AppCard(
                    radius: 30,
                    padding: const .all(7),
                    color: Theme.of(
                      context,
                    ).appBarTheme.backgroundColor?.withValues(alpha: 0.7),
                    child: const Row(
                      mainAxisSize: .min,
                      children: [
                        SizedBox(width: 20, height: 20, child: AppLoading()),
                        Gap(10),
                        AppText(text: 'Loading...'),
                      ],
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ),
      ),
    );
  }

  Widget _actionLayer(BuildContext context) {
    return Obx(() {
      if (c.mode == .savePlace || c.isRouting) {
        return const SizedBox.shrink();
      }
      return Positioned(
        right: 10,
        bottom:
            MediaQuery.of(context).viewPadding.bottom +
            kBottomNavigationBarHeight +
            140,
        child: MapAction(c: c),
      );
    });
  }

  Widget _placeDetailContent(BuildContext context) {
    final theme = Theme.of(context);
    return SliverList(
      delegate: SliverChildListDelegate([
        Padding(
          padding: const .symmetric(horizontal: 10),
          child: Row(
            children: [
              AverageRatingWidget(
                reviewModel: ReviewModel(),
                enableResponsive: true,
              ),
              AppText(
                text: ' | ${CounterUtil.format(2300)}',
                fontSize: 12,
                color: theme.textTheme.displayMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
              Padding(
                padding: const .symmetric(horizontal: 10),
                child: CircleAvatar(
                  radius: 2,
                  backgroundColor: theme.textTheme.displayMedium?.color
                      ?.withValues(alpha: 0.5),
                ),
              ),
              AppText(
                text: 'ស្កាយបា និងផាប',
                fontSize: 12,
                color: theme.textTheme.displayMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            ],
          ),
        ),
        const Gap(10),
        Padding(
          padding: const .symmetric(horizontal: 10),
          child: Row(
            children: [
              RowOpenCloseTime(
                fontSize: 12,
                enableResponsive: true,
                placeStatusModel: PlaceStatusModel(
                  status: 'OPEN',
                  labelEn: 'កំពុងបើក',
                  labelKh: 'កំពុងបើក',
                  timeTextEn: 'បិទនៅម៉ោង 8 PM',
                  timeTextKh: 'បិទនៅម៉ោង 8 PM',
                ),
              ),
              AppText(
                text: ' | 12.6km ពីរូបសំណាក់ដំរី',
                fontSize: 12,
                color: theme.textTheme.displayMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            ],
          ),
        ),
        const Gap(10),
        SingleChildScrollView(
          scrollDirection: .horizontal,
          child: Padding(
            padding: const .symmetric(horizontal: 10),
            child: Row(
              spacing: 10,
              children: List.generate(
                5,
                (idx) => const CustomCachedImage(
                  radius: 9,
                  image:
                      'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/31/21/35/1e/caption.jpg?w=1100&h=1100&s=1',
                  width: 130,
                  height: 160,
                ),
              ),
            ),
          ),
        ),
        HorizontalListReview(
          placeDetailModel: PlaceDetailModel(),
          onClaimDataChanged: (data) {},
        ),
      ]),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  const _FilterPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteF8,
      borderRadius: .circular(18),
      child: InkWell(
        borderRadius: .circular(18),
        onTap: () {},
        child: Padding(
          padding: const .symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                text: label,
                fontWeight: .w500,
                fontSize: 11,
                color: AppColors.black,
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: AppColors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

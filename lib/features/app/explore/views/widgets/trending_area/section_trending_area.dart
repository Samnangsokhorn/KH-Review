import 'package:get/get.dart';
import '../../../explore.dart';

class SectionTrendingArea extends StatefulWidget {
  const SectionTrendingArea({super.key});

  @override
  State<SectionTrendingArea> createState() => _SectionTrendingAreaState();
}

class _SectionTrendingAreaState extends State<SectionTrendingArea> {
  final pageController = PageController();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        const TitleWidget(title: 'Trending areas 🚩', showAll: false),
        const Gap(5),
        SizedBox(
          height: 300,
          child: PageView(
            controller: pageController,
            children: [
              _pageViewChildren(),
              _pageViewChildren(),
              _pageViewChildren(),
            ],
          ),
        ),
        const Gap(15),
        Center(child: _PageIndicator(pageCount: 3, controller: pageController)),
        const Gap(5),
      ],
    );
  }

  Widget _pageViewChildren() {
    final scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
    return Container(
      margin: const .symmetric(horizontal: 10),
      width: .infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          fit: .cover,
          image: CachedNetworkImageProvider(
            'https://i.ytimg.com/vi/hWgA3OHIQHI/maxresdefault.jpg',
          ),
        ),
        borderRadius: .circular(14),
      ),
      child: Stack(
        alignment: .bottomCenter,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: .vertical(top: .circular(14)),
                gradient: LinearGradient(
                  begin: .topCenter,
                  end: .bottomCenter,
                  colors: [
                    HexColor.fromHex('#000414').withValues(alpha: 0.6),
                    HexColor.fromHex('#000414').withValues(alpha: 0.4),
                    HexColor.fromHex('#000414').withValues(alpha: 0.0),
                    HexColor.fromHex('#000414').withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Container(
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: .topCenter,
                end: .bottomCenter,
                colors: [
                  scaffoldColor.withValues(alpha: 0),
                  scaffoldColor.withValues(alpha: 0.55),
                  scaffoldColor.withValues(alpha: 0.75),
                  scaffoldColor.withValues(alpha: 0.97),
                ],
              ),
            ),
          ),
          Column(
            crossAxisAlignment: .start,
            children: [
              const Gap(20),
              Padding(
                padding: const .symmetric(horizontal: 20),
                child: AppText(
                  text: 'Koh Norea, Phnom Penh, Cambodia',
                  color: AppColors.white,
                  fontWeight: .w700,
                  enableResponsive: false,
                  fontSize: 20,
                  shadows: [
                    Shadow(
                      color: AppColors.black.withValues(alpha: 0.45),
                      blurRadius: 5,
                    ),
                  ],
                  maxLine: 2,
                ),
              ),
              const Gap(10),
              Container(
                padding: const .symmetric(horizontal: 10, vertical: 8),
                margin: const .symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: .circular(20),
                ),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    AppText(
                      text: 'View details',
                      color: HexColor.fromHex('#182F48'),
                      enableResponsive: false,
                      fontSize: 15,
                      fontWeight: .w500,
                    ),
                    const Gap(3),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15,
                      color: HexColor.fromHex('#182F48'),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 110,
                child: SingleChildScrollView(
                  scrollDirection: .horizontal,
                  child: Padding(
                    padding: const .symmetric(horizontal: 10),
                    child: Row(
                      spacing: 8,
                      children: List.generate(3, (idx) {
                        return TrendingAreaPlaceCard(
                          placeModel: Get.find<HomeController>(
                            tag: AuthenticationService
                                .instance
                                .currentSessionTag,
                          ).listRecommendPlaces[1],
                          width: 280,
                        );
                      }),
                    ),
                  ),
                ),
              ),
              const Gap(6),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.controller, required this.pageCount});

  final PageController controller;
  final int pageCount;

  final Duration duration = const Duration(milliseconds: 300);
  final Curve curve = Curves.easeInOut;

  int get _currentIndex {
    if (!controller.hasClients || controller.page == null) {
      return controller.initialPage;
    }
    return controller.page!.round().clamp(0, pageCount - 1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final index = _currentIndex;
        final canGoBack = index > 0;
        final canGoForward = index < pageCount - 1;

        return Row(
          mainAxisSize: .min,
          mainAxisAlignment: .center,
          children: [
            _CircleButton(
              icon: Icons.chevron_left_rounded,
              onTap: canGoBack
                  ? () => controller.previousPage(
                      duration: duration,
                      curve: curve,
                    )
                  : null,
            ),
            const SizedBox(width: 28),
            SizedBox(
              width: 60,
              child: Center(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${index + 1}',
                        style: AppTextStyle(fontWeight: .w700),
                      ),
                      TextSpan(
                        text: '/$pageCount',
                        style: AppTextStyle(
                          fontWeight: .w400,
                          color: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.color
                              ?.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  style: AppTextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 28),
            _CircleButton(
              icon: Icons.chevron_right_rounded,
              onTap: canGoForward
                  ? () => controller.nextPage(duration: duration, curve: curve)
                  : null,
            ),
          ],
        );
      },
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return Material(
      color: Colors.white,
      shape: CircleBorder(
        side: BorderSide(
          color: enabled ? const Color(0xFFE3E3E3) : const Color(0xFFF0F0F0),
          width: 1,
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 22,
            color: enabled ? const Color(0xFF111111) : const Color(0xFFBDBDBD),
          ),
        ),
      ),
    );
  }
}

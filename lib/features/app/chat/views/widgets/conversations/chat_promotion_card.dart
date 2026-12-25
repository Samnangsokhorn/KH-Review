import 'dart:async';
import 'package:visibility_detector/visibility_detector.dart';

import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/chat.dart';
import 'package:travel_project/core/locale/locale_key.dart';

class ChatPromotionCard extends StatefulWidget {
  const ChatPromotionCard({
    super.key,
    required this.selectedPage,
    required this.onPageChanged,
  });

  final int selectedPage;
  final ValueChanged<int> onPageChanged;

  static const _promotions = [
    (
      title: 'Promotion 40% for new customer booking now!',
      description: 'Get up to 40% off from 12 June to 23 June 2025',
      artworkUrl:
          'https://d1csarkz8obe9u.cloudfront.net/posterpreviews/food-poster-design-template-39a7eec2a3781230073fbf97ab800114_screen.jpg?ts=1738010986',
    ),
    (
      title: 'Weekend coffee deal for you',
      description: 'Buy one drink and receive your second drink free',
      artworkUrl:
          'https://d1csarkz8obe9u.cloudfront.net/posterpreviews/kuning-profesional-restaurant-promotion-pamfl-design-template-5d7f7e17853234ef3ed48f2f4d4b4e21_2e1c7e1d-bbac-4aa7-818c-89d3598df5dc_screen.webp?ts=1784460371',
    ),
    (
      title: 'Stay longer and save more',
      description: 'Special room rates for stays of two nights or more',
      artworkUrl:
          'https://d1csarkz8obe9u.cloudfront.net/posterpreviews/merah-modern-%26-minimal-bbq-night-promotion-pa-design-template-29493fb440879dc9d29572bbc026db17_e3e48a15-1f36-49b5-a85a-d100ce1cafe9_screen.webp?ts=1784459783',
    ),
  ];

  @override
  State<ChatPromotionCard> createState() => _ChatPromotionCardState();
}

class _ChatPromotionCardState extends State<ChatPromotionCard>
    with WidgetsBindingObserver {
  late final PageController _pageController;
  Timer? _autoSlideTimer;
  bool _visible = false;
  bool _tickerEnabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _startAutoSlide();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _startAutoSlide();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _pageController = PageController(
      initialPage: widget.selectedPage.clamp(
        0,
        ChatPromotionCard._promotions.length - 1,
      ),
      viewportFraction: 0.94,
    );

    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = null;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!_visible ||
        !_tickerEnabled ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return;
    }

    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pageController.hasClients) return;

      final currentPage = _pageController.page?.round() ?? 0;

      final nextPage = (currentPage + 1) % ChatPromotionCard._promotions.length;

      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void didUpdateWidget(covariant ChatPromotionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedPage == oldWidget.selectedPage ||
        !_pageController.hasClients) {
      return;
    }

    final currentPage = _pageController.page?.round();
    if (currentPage == widget.selectedPage) return;

    _pageController.animateToPage(
      widget.selectedPage,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: ObjectKey(this),
      onVisibilityChanged: (info) {
        final visible = info.visibleFraction > 0;
        if (_visible == visible) return;
        _visible = visible;
        _startAutoSlide();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 14, 8, 6),
            child: Row(
              crossAxisAlignment: .center,
              children: [
                const AppText(
                  text: LocaleKeys.newPromotions,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                const Spacer(),
                Row(
                  children: [
                    AppText(
                      text: LocaleKeys.viewAll,
                      fontSize: 11,
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.8),
                    ),
                    const Gap(2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Theme.of(context).textTheme.displayMedium?.color,
                      size: 24,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Gap(12),

          SizedBox(
            height: 128,
            width: double.infinity,
            child: PageView.builder(
              controller: _pageController,
              padEnds: false,
              physics: const PageScrollPhysics(),
              itemCount: ChatPromotionCard._promotions.length,

              onPageChanged: (index) {
                widget.onPageChanged(index);
                _startAutoSlide();
              },

              itemBuilder: (context, index) {
                final isFirst = index == 0;
                return Padding(
                  padding: EdgeInsets.only(right: 13, left: isFirst ? 13 : 0),
                  child: _PromotionSlide(
                    promotion: ChatPromotionCard._promotions[index],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PromotionSlide extends StatelessWidget {
  const _PromotionSlide({required this.promotion});

  final ({String title, String description, String artworkUrl}) promotion;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            promotion.artworkUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return ColoredBox(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.16),
              );
            },
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xD9000B25), Color(0x52000B25)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 26, 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: promotion.title,
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  maxLine: 2,
                  enableResponsive: false,
                ),
                const Gap(12),

                AppText(
                  text: promotion.description,
                  color: Colors.white.withValues(alpha: 0.76),
                  fontSize: 12,
                  maxLine: 2,
                  enableResponsive: false,
                ),

                const Spacer(),

                Row(
                  children: [
                    AppText(
                      text: LocaleKeys.clickToReadDetails,
                      color: Colors.white.withValues(alpha: 0.76),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      enableResponsive: false,
                    ),

                    const Gap(4),

                    Container(
                      padding: .all(0.5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

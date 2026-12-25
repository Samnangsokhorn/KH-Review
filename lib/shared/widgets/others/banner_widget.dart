import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/custom_scroll_indicator_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class BannerWidget extends StatefulWidget {
  const BannerWidget({
    super.key,
    required this.images,
    this.showIndicator = true,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.aspectRatio = 3 / 4,
    this.autoScroll = true,
    this.radius = 6,
  });
  final List<String> images;
  final bool showIndicator;
  final EdgeInsets margin;
  final Function(int index)? onTap;
  final double aspectRatio;
  final bool autoScroll;
  final double radius;

  @override
  State<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends State<BannerWidget> {
  final _scrollController = ScrollController();
  final double indcatorWidth = 5;
  final double horizontalMargin = 5;
  final int indicatorCount = 5;

  int currentIndex = 0;
  int previousIndex = 0;
  int _visibleStartIndex = 0;
  late int _visibleEndIndex;

  bool get _isForwardScroll => currentIndex > previousIndex;

  int get _getLastVisibleEndIndex => indicatorCount - 1;

  int get _lastIndex => widget.images.length - 1;

  void _onPageChanged(int index) {
    setState(() {
      previousIndex = currentIndex;
      currentIndex = index;

      if (widget.images.length <= indicatorCount) {
        _visibleStartIndex = 0;
        _visibleEndIndex = widget.images.length - 1;
        return;
      }

      if (_isForwardScroll &&
          currentIndex >= _getLastVisibleEndIndex &&
          currentIndex < _lastIndex) {
        if (currentIndex == _visibleEndIndex) {
          _scrollController.animateTo(
            (currentIndex - (indicatorCount - 2)) *
                (indcatorWidth + horizontalMargin),
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          _visibleStartIndex++;
          _visibleEndIndex++;
        }
      } else if (!_isForwardScroll && currentIndex == 0) {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        _visibleStartIndex = 0;
        _visibleEndIndex = _getLastVisibleEndIndex;
      } else if (!_isForwardScroll && currentIndex < _lastIndex) {
        if (currentIndex == _visibleStartIndex) {
          _scrollController.animateTo(
            (currentIndex - 1) * (indcatorWidth + horizontalMargin),
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
          _visibleStartIndex--;
          _visibleEndIndex--;
        }
      } else if (_isForwardScroll && currentIndex == _lastIndex) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void initState() {
    if (widget.images.length <= indicatorCount) {
      _visibleEndIndex = widget.images.length - 1;
    } else {
      _visibleEndIndex = indicatorCount - 1;
    }
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.margin,
      child: GestureDetector(
        onTap: () {
          if (widget.onTap != null) widget.onTap!(currentIndex);
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius),
              child: CarouselSlider.builder(
                itemCount: widget.images.length,
                itemBuilder: (context, index, realIndex) {
                  return CustomCachedImage(
                    image: widget.images[index],
                    width: double.infinity,
                    radius: widget.radius,
                  );
                },
                options: CarouselOptions(
                  enableInfiniteScroll: false,
                  viewportFraction: 1,
                  autoPlay: widget.autoScroll,
                  aspectRatio: widget.aspectRatio,
                  autoPlayInterval: const Duration(seconds: 3),
                  onPageChanged: (index, reason) {
                    if (widget.showIndicator) {
                      _onPageChanged(index);
                    }
                  },
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.53),
                  borderRadius: .circular(6),
                ),
                padding: const .symmetric(horizontal: 5, vertical: 4),
                child: AppText(
                  text: '${currentIndex + 1}/${widget.images.length}',
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: .w500,
                  enableResponsive: false,
                ),
              ),
            ),
            if (widget.showIndicator)
              Positioned(
                bottom: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: CustomScrollIndicatorWidget(
                    visibleStartIndex: _visibleStartIndex,
                    visibleEndIndex: _visibleEndIndex,
                    itemCount: widget.images.length,
                    scrollController: _scrollController,
                    currentIndex: currentIndex,
                    indicatorCount: indicatorCount,
                    activeColor: AppColors.white,
                    inActiveColor: AppColors.white.withValues(alpha: 0.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

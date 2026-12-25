import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/shared/widgets/others/custom_scroll_indicator_widget.dart';

class ImageVideoBannerWidget extends StatefulWidget {
  const ImageVideoBannerWidget({
    super.key,
    required this.carouselSliderController,
    required this.children,
    this.onPageChanged,
    this.autoPlay = true,
    this.bottomIndicatorPosition = 10,
    this.height,
  });

  final CarouselSliderController carouselSliderController;
  final List<Widget> children;
  final void Function(int index)? onPageChanged;
  final bool autoPlay;
  final double bottomIndicatorPosition;
  final double? height;

  @override
  State<ImageVideoBannerWidget> createState() => _ImageVideoBannerWidgetState();
}

class _ImageVideoBannerWidgetState extends State<ImageVideoBannerWidget> {
  int currentIndex = 0;
  int previousIndex = 0;
  int _visibleStartIndex = 0;
  late int _visibleEndIndex;
  final _scrollController = ScrollController();
  final double indcatorWidth = 5;
  final double horizontalMargin = 5;
  final int indicatorCount = 6;

  bool get _isForwardScroll => currentIndex > previousIndex;

  int get _getLastVisibleEndIndex => indicatorCount - 1;

  int get _lastIndex => widget.children.length - 1;

  void _onPageChanged(int index) {
    setState(() {
      previousIndex = currentIndex;
      currentIndex = index;

      if (widget.children.length <= indicatorCount) {
        _visibleStartIndex = 0;
        _visibleEndIndex = widget.children.length - 1;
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
    if (widget.children.length <= indicatorCount) {
      _visibleEndIndex = widget.children.length - 1;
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

  CarouselOptions get options => CarouselOptions(
    enableInfiniteScroll: false,
    onPageChanged: (index, reason) async {
      _onPageChanged(index);
      if (widget.onPageChanged != null) widget.onPageChanged!(index);
    },
    aspectRatio: placeCoverAspectRatio,
    viewportFraction: 1,
    autoPlay: widget.autoPlay,
    autoPlayInterval: const Duration(seconds: 3),
    autoPlayAnimationDuration: Duration(
      milliseconds: currentIndex == widget.children.length - 1 ? 300 : 800,
    ),
    height: widget.height,
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.bottomCenter,
      children: [
        CarouselSlider(
          disableGesture: false,
          carouselController: widget.carouselSliderController,
          items: widget.children,
          options: options,
        ),
        if (widget.children.length > 1)
          Positioned(
            bottom: widget.bottomIndicatorPosition,
            child: CustomScrollIndicatorWidget(
              visibleStartIndex: _visibleStartIndex,
              visibleEndIndex: _visibleEndIndex,
              currentIndex: currentIndex,
              indicatorCount: indicatorCount,
              scrollController: _scrollController,
              itemCount: widget.children.length,
            ),
          ),
      ],
    );
  }
}

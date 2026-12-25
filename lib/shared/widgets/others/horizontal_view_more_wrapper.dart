import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/material.dart';

class HorizontalViewMoreWrapper extends StatelessWidget {
  HorizontalViewMoreWrapper({
    super.key,
    this.controller,
    this.offsetToArmed = 110,
    required this.child,
    required this.viewMoreWidget,
    this.onViewMore,
  });

  final IndicatorController? controller;
  final double offsetToArmed;
  final Widget child;
  final Widget viewMoreWidget;
  final VoidCallback? onViewMore;

  final _durations = RefreshIndicatorDurations(
    cancelDuration: .zero,
    completeDuration: .zero,
    settleDuration: .zero,
    finalizeDuration: .zero,
  );

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      controller: controller,
      offsetToArmed: offsetToArmed,
      onRefresh: () async => onViewMore?.call(),
      trigger: .trailingEdge,
      durations: _durations,
      builder: _viewMoreMomentsBuilder,
      child: child,
    );
  }

  Widget _viewMoreMomentsBuilder(
    BuildContext context,
    Widget child,
    IndicatorController controller,
  ) => Container(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Stack(
      alignment: .centerRight,
      children: [
        child,
        Transform.translate(
          offset: Offset(offsetToArmed - (offsetToArmed * controller.value), 0),
          child: Opacity(
            opacity: controller.value.clamp(0, 1),
            child: viewMoreWidget,
          ),
        ),
      ],
    ),
  );
}

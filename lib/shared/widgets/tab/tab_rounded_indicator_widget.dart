import 'package:travel_project/features/auth/auth.dart';

class TabRoundedIndicatorWidget extends StatelessWidget {
  const TabRoundedIndicatorWidget({
    super.key,
    required this.children,
    this.tabController,
    this.padding,
    this.color,
    this.fontSize = 13,
    this.onTap,
    this.isScrollable = true,
    this.labelRightPadding = 35,
    this.showIndicator = true,
  });

  final TabController? tabController;
  final List<Tab> children;
  final EdgeInsets? padding;
  final Color? color;
  final double fontSize;
  final void Function(int)? onTap;
  final bool isScrollable;
  final double labelRightPadding;
  final bool showIndicator;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: tabController,
      padding: padding,
      unselectedLabelStyle: Theme.of(context).tabBarTheme.unselectedLabelStyle
          ?.copyWith(
            color: AppColors.whiteDarker,
            fontSize: getResponsive(fontSize),
            fontWeight: FontWeight.w500,
          ),
      labelStyle: Theme.of(context).tabBarTheme.unselectedLabelStyle?.copyWith(
        color: AppColors.blue,
        fontSize: getResponsive(fontSize),
        fontWeight: FontWeight.w500,
      ),
      labelPadding: .only(right: labelRightPadding),
      indicatorPadding: .only(right: labelRightPadding, bottom: 4),
      indicator: showIndicator
          ? CustomTabIndicator(width: 24, borderRadius: 32, color: color)
          : const BoxDecoration(),
      onTap: (value) {
        if (onTap != null) onTap!(value);
      },
      isScrollable: isScrollable,
      tabs: children,
    );
  }
}

class CustomTabIndicator extends Decoration {
  const CustomTabIndicator({
    required this.width,
    this.borderRadius = 0,
    this.color,
  });

  final double width;
  final double borderRadius;
  final Color? color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _CustomTabIndicatorPainter(
      width: width,
      borderRadius: borderRadius,
      color: color,
    );
  }
}

class _CustomTabIndicatorPainter extends BoxPainter {
  _CustomTabIndicatorPainter({
    required this.width,
    required this.borderRadius,
    this.color,
  });

  final double width;
  final double borderRadius;
  final Color? color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Paint paint = Paint()
      ..color = color ?? AppColors.blue
      ..style = PaintingStyle.fill;

    const double indicatorHeight = 3.0;
    final Rect rect = Rect.fromLTWH(
      offset.dx + (configuration.size!.width - width) / 2,
      configuration.size!.height - indicatorHeight,
      width,
      indicatorHeight,
    );

    final RRect rRect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(borderRadius),
    );

    canvas.drawRRect(rRect, paint);
  }
}

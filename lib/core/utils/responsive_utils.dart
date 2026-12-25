import 'package:flutter/widgets.dart';
import 'package:travel_project/core/constant/app_size.dart';

class ResponsiveUtils {
  ResponsiveUtils._();

  static bool get isSmallPhone => AppSize.shortestSide < 390;

  static bool get isNormalPhone =>
      AppSize.shortestSide >= 390 && AppSize.shortestSide < 430;

  static bool get isLargePhone =>
      AppSize.shortestSide >= 430 && AppSize.shortestSide < 600;

  static bool get isTablet => AppSize.shortestSide >= 600;

  static T value<T>({
    BuildContext? context,
    required T small,
    required T normal,
    required T large,
    T? tablet,
  }) {
    final shortestSide = context == null
        ? AppSize.shortestSide
        : MediaQuery.sizeOf(context).shortestSide;

    if (shortestSide < 390) return small;
    if (shortestSide < 430) return normal;
    if (shortestSide < 600) return large;

    return tablet ?? large;
  }

  static double scale(
    double value, {
    BuildContext? context,
    double designWidth = 412,
    double minScale = 0.92,
    double maxScale = 1.08,
  }) {
    final width = context == null
        ? AppSize.appWidth
        : MediaQuery.sizeOf(context).width;

    final factor = (width / designWidth).clamp(minScale, maxScale);

    return value * factor;
  }
}

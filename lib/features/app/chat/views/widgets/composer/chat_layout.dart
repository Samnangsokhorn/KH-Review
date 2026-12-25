import 'package:flutter/widgets.dart';
import 'package:travel_project/core/utils/responsive_utils.dart';

class ChatLayout {
  ChatLayout._();

  static const double compactComposerControlSize = 40;
  // static const double largeComposerControlSize = 48;
  static const double largeComposerControlSize = 44;
  static const double composerControlGap = 8;
  static const double composerVerticalHitExtension = 4;
  // Keep at least a small untappable inset. Android's reserved system-gesture
  // inset can increase this up to the edge of the visible control.
  static const double composerScreenEdgeGap = 4;

  static const double composerDesignSize = 40;
  static const double scrollToBottomDesignSize = 37;
  static const double scrollToBottomIconDesignSize = 19;
  static const double scrollToBottomRightDesignInset = 10;
  static const double scrollToBottomBottomDesignInset = 0;

  static double composerControlSize(BuildContext context) =>
      ResponsiveUtils.value<double>(
        context: context,
        small: compactComposerControlSize,
        normal: compactComposerControlSize,
        large: largeComposerControlSize,
        tablet: largeComposerControlSize,
      );

  static double composerScale(BuildContext context) =>
      composerControlSize(context) / composerDesignSize;

  static double composerControlRadius(BuildContext context) =>
      composerControlSize(context) / 2;

  static double composerHorizontalPadding(BuildContext context) =>
      ResponsiveUtils.value<double>(
        context: context,
        small: 14,
        normal: 14,
        large: 20,
        tablet: 20,
      );

  static double composerEdgeOuterGap(
    BuildContext context, {
    required bool leading,
  }) {
    final systemInsets = MediaQuery.systemGestureInsetsOf(context);
    final systemEdgeInset = leading ? systemInsets.left : systemInsets.right;

    return systemEdgeInset.clamp(
      composerScreenEdgeGap,
      composerHorizontalPadding(context),
    );
  }

  static double composerEdgeHitWidth(
    BuildContext context, {
    required double outerGap,
  }) {
    return composerHorizontalPadding(context) +
        composerControlSize(context) -
        outerGap +
        composerControlGap;
  }

  static double composerEdgeHitHeight(BuildContext context) =>
      composerControlSize(context) + composerVerticalHitExtension;

  static double scrollToBottomSize(BuildContext context) =>
      scrollToBottomDesignSize * composerScale(context);

  static double scrollToBottomIconSize(BuildContext context) =>
      scrollToBottomIconDesignSize * composerScale(context);

  static double scrollToBottomRightInset(BuildContext context) =>
      composerHorizontalPadding(context);

  static double scrollToBottomBottomInset(BuildContext context) =>
      scrollToBottomBottomDesignInset * composerScale(context);
}

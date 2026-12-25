import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:travel_project/features/app/chat/services/chat_blur_policy.dart';

class ChatBlurryBackground extends StatelessWidget {
  const ChatBlurryBackground({
    super.key,
    this.child = const SizedBox.expand(),
    this.borderRadius = BorderRadius.zero,
    this.blurSigma = 16,
    this.blurSigmaX,
    this.blurSigmaY,
    this.tint,
    this.border,
    this.padding,
    this.enabled = true,
    this.blendMode = BlendMode.srcOver,
    this.clipBehavior = Clip.antiAlias,
    this.ignorePointer = false,
    this.reduceOnLowEndDevices = false,
    this.reducedTint,
    this.grouped = false,
  }) : assert(blurSigma >= 0),
       assert(blurSigmaX == null || blurSigmaX >= 0),
       assert(blurSigmaY == null || blurSigmaY >= 0);

  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;
  final double? blurSigmaX;
  final double? blurSigmaY;
  final Color? tint;
  final BoxBorder? border;
  final EdgeInsetsGeometry? padding;
  final bool enabled;
  final BlendMode blendMode;
  final Clip clipBehavior;
  final bool ignorePointer;

  /// Replace the blur with [reducedTint] when [ChatBlurPolicy] asks for it.
  /// Meant for surfaces that scroll, where blur is re-rendered every frame.
  final bool reduceOnLowEndDevices;
  final Color? reducedTint;

  /// Share one blur pass with the other grouped surfaces under the nearest
  /// [ChatBackdropGroup]. Only for surfaces that never sit on top of each
  /// other; without a group ancestor this behaves like a normal blur.
  final bool grouped;

  static final Map<(double, double), ImageFilter> _filterCache = {};

  static ImageFilter _filter(double sigmaX, double sigmaY) =>
      _filterCache.putIfAbsent((
        sigmaX,
        sigmaY,
      ), () => ImageFilter.blur(sigmaX: sigmaX, sigmaY: sigmaY));

  @override
  Widget build(BuildContext context) {
    if (!reduceOnLowEndDevices) return _build(context, reduceBlur: false);

    return ValueListenableBuilder<bool>(
      valueListenable: ChatBlurPolicy.reduceScrollingBlur,
      builder: (context, reduceBlur, _) =>
          _build(context, reduceBlur: reduceBlur),
    );
  }

  Widget _build(BuildContext context, {required bool reduceBlur}) {
    final sigmaX = blurSigmaX ?? blurSigma;
    final sigmaY = blurSigmaY ?? blurSigma;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveTint =
        tint ??
        Theme.of(context).textTheme.displayMedium?.color?.withValues(
          alpha: isDark ? 0.2 : 0.1,
        ) ??
        Colors.transparent;

    Widget content = child;

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    content = DecoratedBox(
      decoration: BoxDecoration(
        color: reduceBlur ? reducedTint ?? effectiveTint : effectiveTint,
        borderRadius: borderRadius,
        border: border,
      ),
      child: content,
    );

    // Without blur the decoration already paints the rounded shape, so the
    // clip and backdrop layers can be skipped entirely.
    Widget result = reduceBlur
        ? content
        : ClipRRect(
            borderRadius: borderRadius,
            clipBehavior: clipBehavior,
            child: grouped
                ? BackdropFilter.grouped(
                    enabled: enabled,
                    blendMode: blendMode,
                    filter: _filter(sigmaX, sigmaY),
                    child: content,
                  )
                : BackdropFilter(
                    enabled: enabled,
                    blendMode: blendMode,
                    filter: _filter(sigmaX, sigmaY),
                    child: content,
                  ),
          );

    if (ignorePointer) {
      result = IgnorePointer(child: result);
    }

    return result;
  }
}

/// Lets the [ChatBlurryBackground.grouped] surfaces below it be blurred in a
/// single pass instead of one pass each. The key is kept in state so rebuilds
/// do not start a new group.
class ChatBackdropGroup extends StatefulWidget {
  const ChatBackdropGroup({super.key, required this.child});

  final Widget child;

  @override
  State<ChatBackdropGroup> createState() => _ChatBackdropGroupState();
}

class _ChatBackdropGroupState extends State<ChatBackdropGroup> {
  final BackdropKey _backdropKey = BackdropKey();

  @override
  Widget build(BuildContext context) {
    return BackdropGroup(backdropKey: _backdropKey, child: widget.child);
  }
}

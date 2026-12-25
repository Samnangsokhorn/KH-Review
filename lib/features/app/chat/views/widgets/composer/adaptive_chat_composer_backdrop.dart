import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:travel_project/features/app/chat/services/chat_blur_policy.dart';

class AdaptiveChatComposerBackdrop extends StatelessWidget {
  const AdaptiveChatComposerBackdrop({
    super.key,
    this.surfaceColor,
    this.fadeExtent,
    this.blurEnabled = true,
  });

  final Color? surfaceColor;

  final double? fadeExtent;

  final bool blurEnabled;

  static final Map<double, ImageFilter> _blurFilters = <double, ImageFilter>{};

  static ImageFilter _blurFilter(double sigma) => _blurFilters.putIfAbsent(
    sigma,
    () => ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  );

  @override
  Widget build(BuildContext context) {
    const profile = _ComposerBackdropProfile();
    final color = surfaceColor ?? Theme.of(context).cardColor;
    final requestedFadeExtent = fadeExtent ?? profile.fadeExtent;

    assert(requestedFadeExtent >= 0);

    return IgnorePointer(
      child: ClipRect(
        clipBehavior: Clip.hardEdge,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            if (!height.isFinite || height <= 0) {
              return const SizedBox.shrink();
            }

            final fadeStop = (requestedFadeExtent / height).clamp(0.0, 1.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: ChatBlurPolicy.reduceScrollingBlur,
                  builder: (context, reduceBlur, _) => reduceBlur
                      ? ColoredBox(
                          color: color.withValues(
                            alpha: profile.reducedTintAlpha,
                          ),
                        )
                      : BackdropFilter(
                          enabled: blurEnabled,
                          filter: _blurFilter(profile.blurSigma),
                          child: ColoredBox(
                            color: color.withValues(
                              alpha: profile.blurTintAlpha,
                            ),
                          ),
                        ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: fadeStop == 0
                          ? const [0.0, 1.0]
                          : [0.0, fadeStop, 1.0],
                      colors: fadeStop == 0
                          ? [
                              color.withValues(alpha: profile.edgeMaskAlpha),
                              color.withValues(alpha: profile.bottomTintAlpha),
                            ]
                          : [
                              color.withValues(alpha: 0),
                              color.withValues(alpha: profile.edgeMaskAlpha),
                              color.withValues(alpha: profile.bottomTintAlpha),
                            ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ComposerBackdropProfile {
  const _ComposerBackdropProfile()
    : blurSigma = 2,
      fadeExtent = 18,
      blurTintAlpha = 0.03,
      // Without blur the messages behind show through sharply, so tint more.
      reducedTintAlpha = 0.05,
      edgeMaskAlpha = 0.12,
      bottomTintAlpha = 0.32;

  final double blurSigma;
  final double fadeExtent;
  final double blurTintAlpha;
  final double reducedTintAlpha;
  final double edgeMaskAlpha;
  final double bottomTintAlpha;
}

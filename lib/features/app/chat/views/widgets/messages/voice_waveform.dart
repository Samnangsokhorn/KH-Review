import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class VoiceWaveform extends StatefulWidget {
  const VoiceWaveform({
    super.key,
    required this.samples,
    required this.activeColor,
    required this.inactiveColor,
    this.progress = 0,
    this.height = 26,
    this.live = false,
    this.onSeek,
    this.liveRightGap = 10,
  });

  final List<int> samples;
  final Color activeColor;
  final Color inactiveColor;
  final double progress;
  final double height;
  final bool live;
  final ValueChanged<double>? onSeek;
  final double liveRightGap;

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform>
    with SingleTickerProviderStateMixin {
  static const _fallbackSamples = <int>[
    18,
    42,
    68,
    35,
    82,
    54,
    30,
    74,
    48,
    88,
    40,
    62,
    28,
    70,
    52,
    34,
    78,
    45,
    66,
    25,
    58,
    38,
    72,
    32,
  ];

  late final AnimationController _morphController;
  late List<double> _fromSamples;
  late List<double> _toSamples;

  @override
  void initState() {
    super.initState();
    _toSamples = _normalizedSamples(widget.samples);
    _fromSamples = List<double>.filled(_toSamples.length, 4);
    _morphController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.live ? 65 : 360),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant VoiceWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.live != oldWidget.live) {
      _morphController.duration = Duration(
        milliseconds: widget.live ? 65 : 360,
      );
    }

    if (!listEquals(widget.samples, oldWidget.samples)) {
      final nextSamples = _normalizedSamples(widget.samples);
      _fromSamples = _interpolatedSamples(
        _fromSamples,
        _toSamples,
        _morphController.value,
        targetLength: nextSamples.length,
      );
      _toSamples = nextSamples;
      _morphController.forward(from: 0);
    }
  }

  List<double> _normalizedSamples(List<int> samples) {
    if (widget.live) {
      const liveSampleCount = 60;
      final visible = samples.length > liveSampleCount
          ? samples.sublist(samples.length - liveSampleCount)
          : samples;
      if (visible.isEmpty) return const [4];
      return visible.map((sample) => sample.clamp(4, 100).toDouble()).toList();
    }

    final source = samples.isEmpty ? _fallbackSamples : samples;
    final peak = source.fold<int>(1, math.max);
    final scale = peak <= 31
        ? 31.0
        : peak > 100
        ? peak.toDouble()
        : 100.0;
    return source
        .map((sample) => ((sample / scale) * 100).clamp(4, 100).toDouble())
        .toList();
  }

  List<double> _interpolatedSamples(
    List<double> from,
    List<double> to,
    double progress, {
    required int targetLength,
  }) {
    final fromValues = resampleWaveform(from, targetLength);
    final toValues = resampleWaveform(to, targetLength);
    return List<double>.generate(
      targetLength,
      (index) =>
          fromValues[index] +
          ((toValues[index] - fromValues[index]) * progress),
    );
  }

  @override
  void dispose() {
    _morphController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        void seekAt(double dx) {
          if (widget.onSeek == null || constraints.maxWidth <= 0) return;
          widget.onSeek!((dx / constraints.maxWidth).clamp(0.0, 1.0));
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onSeek == null
              ? null
              : (details) => seekAt(details.localPosition.dx),
          onHorizontalDragUpdate: widget.onSeek == null
              ? null
              : (details) => seekAt(details.localPosition.dx),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _morphController,
              builder: (context, child) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(end: widget.progress.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedProgress, child) {
                    return CustomPaint(
                      painter: _VoiceWaveformPainter(
                        fromSamples: _fromSamples,
                        toSamples: _toSamples,
                        morphProgress: Curves.easeOutCubic.transform(
                          _morphController.value,
                        ),
                        playbackProgress: animatedProgress,
                        activeColor: widget.activeColor,
                        inactiveColor: widget.inactiveColor,
                        live: widget.live,
                        liveRightGap: widget.liveRightGap,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _VoiceWaveformPainter extends CustomPainter {
  const _VoiceWaveformPainter({
    required this.fromSamples,
    required this.toSamples,
    required this.morphProgress,
    required this.playbackProgress,
    required this.activeColor,
    required this.inactiveColor,
    required this.live,
    required this.liveRightGap,
  });

  final List<double> fromSamples;
  final List<double> toSamples;
  final double morphProgress;
  final double playbackProgress;
  final Color activeColor;
  final Color inactiveColor;
  final bool live;
  final double liveRightGap;

  // static const double _liveRightGap = 100;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final barStep = live ? 5.0 : 4.0;
    final availableWidth = live
        ? math.max(0.0, size.width - liveRightGap)
        : size.width;
    final availableBarCount = math.max(1, (availableWidth / barStep).floor());
    final barCount = availableBarCount;
    if (barCount == 0) return;

    final fromValues = resampleWaveform(fromSamples, barCount);
    final toValues = resampleWaveform(toSamples, barCount);
    // this is the number of bars that will be drawn with a fixed height of 4 on the edges of the waveform when live is true
    final quietEdgeBarCount = live
        ? math.min(2, math.max(0, (barCount - 1) ~/ 2))
        : 0;
    final heights = List<double>.generate(barCount, (index) {
      if (live &&
          (index < quietEdgeBarCount ||
              index >= barCount - quietEdgeBarCount)) {
        return 4;
      }
      final value =
          fromValues[index] +
          ((toValues[index] - fromValues[index]) * morphProgress);
      if (live) {
        // amout of bars that will be drawn in a stair shape from the edge to the center
        const stairBarCount = 4;
        final edgeDistance = math.min(index, barCount - 1 - index);
        final stairIndex = edgeDistance - quietEdgeBarCount;
        if (stairIndex >= 0 && stairIndex < stairBarCount) {
          final maximumHeight = ((stairIndex + 1) * 20).toDouble();
          return math.min(value, maximumHeight);
        }
        return value;
      }

      final reveal = (morphProgress * barCount - index).clamp(0.0, 1.0);
      return value * reveal;
    });

    if (live) {
      _drawBars(
        canvas,
        size,
        heights,
        activeColor,
        barStep: barStep,
        leftOffset: math.max(
          0.0,
          size.width - liveRightGap - (barCount * barStep),
        ),
      );
      return;
    }

    _drawBars(canvas, size, heights, inactiveColor, barStep: barStep);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, size.width * playbackProgress, size.height),
    );
    _drawBars(canvas, size, heights, activeColor, barStep: barStep);
    canvas.restore();
  }

  void _drawBars(
    Canvas canvas,
    Size size,
    List<double> heights,
    Color color, {
    required double barStep,
    double leftOffset = 0,
  }) {
    final paint = Paint()..color = color;
    for (var index = 0; index < heights.length; index++) {
      _drawBar(
        canvas,
        size,
        index,
        heights[index],
        paint,
        barStep: barStep,
        leftOffset: leftOffset,
      );
    }
  }

  void _drawBar(
    Canvas canvas,
    Size size,
    int index,
    double sample,
    Paint paint, {
    required double barStep,
    double leftOffset = 0,
  }) {
    const barWidth = 2.0;
    final normalized = (sample / 100).clamp(0.0, 1.0);
    final height = 3 + (normalized * (size.height - 3));
    final centerY = size.height / 2;
    final left = leftOffset + (index * barStep) + ((barStep - barWidth) / 2);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, centerY - (height / 2), barWidth, height),
      Radius.circular(barWidth),
    );
    canvas.drawRRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _VoiceWaveformPainter oldDelegate) {
    return oldDelegate.morphProgress != morphProgress ||
        oldDelegate.playbackProgress != playbackProgress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.live != live ||
        oldDelegate.liveRightGap != liveRightGap ||
        !listEquals(oldDelegate.fromSamples, fromSamples) ||
        !listEquals(oldDelegate.toSamples, toSamples);
  }
}

List<double> resampleWaveform(List<double> samples, int targetLength) {
  if (targetLength <= 0) return const [];
  if (samples.isEmpty) return List<double>.filled(targetLength, 4);
  if (samples.length == targetLength) return List<double>.from(samples);

  if (targetLength > samples.length) {
    return List<double>.generate(targetLength, (index) {
      final position = targetLength == 1
          ? 0.0
          : index * (samples.length - 1) / (targetLength - 1);
      final left = position.floor();
      final right = math.min(left + 1, samples.length - 1);
      final fraction = position - left;
      return samples[left] + ((samples[right] - samples[left]) * fraction);
    });
  }

  return List<double>.generate(targetLength, (index) {
    final start = (index * samples.length / targetLength).floor();
    final end = math.max(
      start + 1,
      ((index + 1) * samples.length / targetLength).ceil(),
    );
    var peak = samples[start];
    for (
      var sampleIndex = start + 1;
      sampleIndex < math.min(end, samples.length);
      sampleIndex++
    ) {
      peak = math.max(peak, samples[sampleIndex]);
    }
    return peak;
  });
}

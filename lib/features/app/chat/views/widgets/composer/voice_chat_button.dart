import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/compose_action.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';

const _recordingWaveColor = Color(0xFF82AAF4);
const _recordingMicScale = 2.5;
const _recordingWaveReferenceScale = 2.1;
const _recordingMicHorizontalFollow = 0.12;
const _recordingMicVerticalFollow = 0.15;

// Visual placement only; this does not change how far the finger must travel.
const _lockGuideBottomGap = 40.0;
const _lockGuideDragFollow = 0.15;
const _lockGuideRevealDelay = Duration(milliseconds: 250);

Animation<double> _fadeThroughOpacity(Animation<double> animation) {
  return CurvedAnimation(
    parent: animation,
    curve: const Interval(0.5, 1, curve: Curves.easeInOut),
  );
}

Animation<double> _voiceActionOpacity(Animation<double> animation) {
  return CurvedAnimation(
    parent: animation,
    curve: const Interval(0.5, 1, curve: Curves.easeInOut),
    reverseCurve: Curves.easeInOutCubic,
  );
}

class VoiceChatButton extends StatelessWidget {
  const VoiceChatButton({super.key, required this.controller});

  final VoiceRecordController controller;

  @override
  Widget build(BuildContext context) {
    final composerScale = ChatLayout.composerScale(context);

    return Obx(() {
      final recording = controller.isRecording.value;
      final exiting =
          controller.isExitAnimating && !controller.isLockedDeleteSettling;
      final showSolidAction = recording || exiting;
      final locked = controller.isLocked.value;
      final showLockedAction = locked;
      final cancelProgress = recording && !locked
          ? (-controller.dragX / controller.cancelThreshold).clamp(0.0, 1.0)
          : 0.0;

      final lockProgress =
          (-controller.dragY / VoiceRecordController.lockReachDistance).clamp(
            0.0,
            1.0,
          );
      final micDragOffset = recording && !locked
          ? Offset(
              (controller.dragX * _recordingMicHorizontalFollow).clamp(
                -20.0,
                0.0,
              ),
              (controller.dragY * _recordingMicVerticalFollow).clamp(
                -14.0,
                0.0,
              ),
            )
          : Offset.zero;
      final lockedDeleteAnimating =
          controller.isLocked.value &&
          (controller.isDeletePreparing.value || controller.isDeleting.value);
      final showRecordingColor =
          !locked && (recording || controller.isDeleteImpact.value);

      final theme = Theme.of(context);

      return AnimatedScale(
        key: const ValueKey('recording-delete-action-animation'),
        scale: lockedDeleteAnimating ? 0.22 : 1,
        duration: lockedDeleteAnimating
            ? VoiceRecordController.deletePreparationDuration +
                  VoiceRecordController.deleteTravelDuration
            : VoiceRecordController.deleteComposerReturnDuration,
        curve: lockedDeleteAnimating ? Curves.easeInCubic : Curves.easeOutCubic,
        alignment: Alignment.center,
        child: SizedBox(
          width: ChatLayout.composerControlSize(context),
          height: ChatLayout.composerControlSize(context),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: showLockedAction
                ? Alignment.center
                : Alignment.bottomCenter,
            children: [
              Positioned(
                bottom:
                    ChatLayout.composerControlSize(context) +
                    _lockGuideBottomGap,
                child: IgnorePointer(
                  child: _DelayedLockGuide(
                    visible:
                        recording &&
                        !locked &&
                        !controller.isTapRecording.value,
                    child: TweenAnimationBuilder<Offset>(
                      tween: Tween<Offset>(
                        end: Offset(0, controller.dragY * _lockGuideDragFollow),
                      ),
                      duration: locked
                          ? const Duration(milliseconds: 150)
                          : Duration.zero,
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedOffset, child) {
                        return Transform.translate(
                          offset: animatedOffset,
                          child: child,
                        );
                      },
                      child: ChatBlurryBackground(
                        borderRadius: BorderRadius.circular(99),
                        reduceOnLowEndDevices: true,
                        reducedTint: Theme.of(
                          context,
                        ).cardColor.withValues(alpha: 0.1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).cardColor.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 120),
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                child: Icon(
                                  lockProgress > 0.7
                                      ? Icons.lock_rounded
                                      : Icons.lock_open_rounded,
                                  key: ValueKey(lockProgress > 0.7),
                                  size: 18,
                                  color: lockProgress > 0.7
                                      ? theme.primaryColor
                                      : theme.textTheme.displayMedium?.color,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 17,
                                color: theme.textTheme.displayMedium?.color,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    reverseDuration: Duration.zero,
                    transitionBuilder: (child, animation) {
                      final isMicBreath =
                          child.key == const ValueKey('recording-mic-breath');

                      if (!isMicBreath) {
                        return FadeTransition(
                          opacity: _fadeThroughOpacity(animation),
                          child: child,
                        );
                      }

                      final pulseAnimation = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOut,
                        reverseCurve: Curves.easeInOut,
                      );
                      return FadeTransition(
                        opacity: pulseAnimation,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.65,
                            end: 1,
                          ).animate(pulseAnimation),
                          alignment: Alignment.center,
                          child: child,
                        ),
                      );
                    },
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    ),
                    child: recording && !locked
                        ? Transform.translate(
                            key: const ValueKey('recording-mic-breath'),
                            offset: micDragOffset,
                            child: Transform.scale(
                              scale:
                                  _recordingMicScale /
                                  _recordingWaveReferenceScale *
                                  composerScale,
                              // Scoped so the 25 Hz amplitude stream only
                              // rebuilds the pulse, not the whole button.
                              child: Obx(
                                () => _MicSoundPulse(
                                  targetLevel: controller.liveAmplitude.value,
                                ),
                              ),
                            ),
                          )
                        : SizedBox.square(
                            key: ValueKey('idle-mic-breath'),
                            dimension: ChatLayout.composerControlSize(context),
                          ),
                  ),

                  Listener(
                    onPointerDown: (event) {
                      controller.onHoldStart(
                        globalStartX: event.position.dx,
                        screenWidth: MediaQuery.sizeOf(context).width,
                      );
                    },
                    onPointerCancel: (_) {
                      controller.onHoldEnd();
                    },
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (controller.isLocked.value) {
                          controller.send();
                          return;
                        }
                        controller.startFromTap(
                          screenWidth: MediaQuery.sizeOf(context).width,
                        );
                      },
                      onPanUpdate: (details) {
                        controller.onHoldDragBy(details.delta);
                      },
                      onPanEnd: (_) {
                        controller.onHoldEnd();
                      },
                      onLongPressMoveUpdate: controller.onHoldMove,
                      onLongPressEnd: (_) {
                        controller.onHoldEnd();
                      },
                      child: TweenAnimationBuilder<Offset>(
                        tween: Tween<Offset>(end: micDragOffset),
                        duration: locked
                            ? const Duration(milliseconds: 180)
                            : Duration.zero,
                        curve: Curves.easeOutCubic,
                        builder: (context, animatedOffset, child) {
                          return Transform.translate(
                            key: const ValueKey(
                              'recording-mic-drag-translation',
                            ),
                            offset: animatedOffset,
                            child: child,
                          );
                        },
                        child: Transform.rotate(
                          angle:
                              -0.12 *
                              Curves.easeOutCubic.transform(cancelProgress),
                          child: AnimatedSwitcher(
                            duration: controller.isLockedDeleteSettling
                                ? VoiceRecordController
                                      .deleteComposerReturnDuration
                                : const Duration(milliseconds: 160),
                            reverseDuration: Duration.zero,
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) {
                              final opacity = _voiceActionOpacity(animation);
                              final isRecordingMic =
                                  child.key ==
                                  const ValueKey('solid-recording-action');
                              final isReturningIdleMic =
                                  child.key ==
                                      const ValueKey('idle-recording-action') &&
                                  controller.isLockedDeleteSettling;

                              if (isReturningIdleMic) {
                                final motion = CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                );
                                return FadeTransition(
                                  opacity: motion,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.22,
                                      end: 1,
                                    ).animate(motion),
                                    alignment: Alignment.center,
                                    child: child,
                                  ),
                                );
                              }

                              if (!isRecordingMic) {
                                return child;
                              }

                              return FadeTransition(
                                opacity: opacity,
                                child: child,
                              );
                            },
                            layoutBuilder: (currentChild, previousChildren) =>
                                Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
                                  children: [
                                    ...previousChildren,
                                    if (currentChild != null) currentChild,
                                  ],
                                ),
                            child: showSolidAction
                                ? TweenAnimationBuilder<double>(
                                    key: const ValueKey(
                                      'solid-recording-action',
                                    ),
                                    tween: Tween<double>(
                                      begin: 1,
                                      end: exiting
                                          ? 1
                                          : showLockedAction
                                          ? 1
                                          : _recordingMicScale,
                                    ),
                                    duration: exiting
                                        ? VoiceRecordController
                                              .releaseTransitionDuration
                                        : const Duration(milliseconds: 600),
                                    curve: exiting
                                        ? Curves.easeInOutCubic
                                        : Curves.easeOutCubic,
                                    builder: (context, scale, child) {
                                      return Transform.scale(
                                        scale: scale,
                                        alignment: Alignment.center,
                                        child: child,
                                      );
                                    },
                                    child: Builder(
                                      builder: (context) {
                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          curve: Curves.easeInOutCubic,
                                          width: ChatLayout.composerControlSize(
                                            context,
                                          ),
                                          height:
                                              ChatLayout.composerControlSize(
                                                context,
                                              ),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: showRecordingColor
                                                ? HexColor.fromHex('#5290FF')
                                                : Theme.of(context).cardColor
                                                      .withValues(alpha: 0.7),
                                            // border: showLockedAction
                                            //     ? Border.all(
                                            //         color: Colors.white.withValues(
                                            //           alpha: 0.7,
                                            //         ),
                                            //         width: 3,
                                            //         strokeAlign: BorderSide
                                            //             .strokeAlignOutside,
                                            //       )
                                            //     : null,
                                          ),
                                          child: Center(
                                            child: Transform.translate(
                                              offset: const Offset(1, 1),
                                              child: AnimatedSwitcher(
                                                duration: const Duration(
                                                  milliseconds: 150,
                                                ),
                                                switchInCurve: Curves.easeOut,
                                                switchOutCurve: Curves.easeIn,
                                                transitionBuilder:
                                                    (child, animation) =>
                                                        FadeTransition(
                                                          opacity: animation,
                                                          child: child,
                                                        ),
                                                child: SvgWidget(
                                                  key: ValueKey(
                                                    showLockedAction,
                                                  ),
                                                  svg: showLockedAction
                                                      ? AssetSVG.chatSend
                                                      : AssetSVG
                                                            .chatOutlineVoice,
                                                  width: showLockedAction
                                                      ? 18
                                                      : 14,
                                                  height: showLockedAction
                                                      ? 18
                                                      : 14,
                                                  color: showRecordingColor
                                                      ? AppColors.white
                                                      : Theme.of(
                                                          context,
                                                        ).primaryColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                : ComposeAction(
                                    key: const ValueKey(
                                      'idle-recording-action',
                                    ),
                                    svgPath: AssetSVG.chatOutlineVoice,
                                    iconSize: 21,
                                    offset: const Offset(1, 1),
                                    color: Theme.of(
                                      context,
                                    ).textTheme.displayMedium?.color,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

class VoiceChatGestureArea extends StatelessWidget {
  const VoiceChatGestureArea({
    super.key,
    required this.controller,
    required this.child,
  });

  final VoiceRecordController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        controller.onHoldStart(
          globalStartX: event.position.dx,
          screenWidth: MediaQuery.sizeOf(context).width,
        );
      },
      onPointerCancel: (_) {
        controller.onHoldEnd();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (controller.isLocked.value) {
            controller.send();
            return;
          }
          controller.startFromTap(
            screenWidth: MediaQuery.sizeOf(context).width,
          );
        },
        onPanUpdate: (details) {
          controller.onHoldDragBy(details.delta);
        },
        onPanEnd: (_) {
          controller.onHoldEnd();
        },
        onLongPressMoveUpdate: controller.onHoldMove,
        onLongPressEnd: (_) {
          controller.onHoldEnd();
        },
        child: child,
      ),
    );
  }
}

class _DelayedLockGuide extends StatelessWidget {
  const _DelayedLockGuide({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _DelayedHoldVisual(
      visible: visible,
      builder: (context, isVisible) => AnimatedOpacity(
        key: const ValueKey('recording-lock-guide-opacity'),
        duration: const Duration(milliseconds: 150),
        opacity: isVisible ? 1 : 0,
        child: child,
      ),
    );
  }
}

class _DelayedHoldVisual extends StatefulWidget {
  const _DelayedHoldVisual({required this.visible, required this.builder});

  final bool visible;
  final Widget Function(BuildContext context, bool isVisible) builder;

  @override
  State<_DelayedHoldVisual> createState() => _DelayedHoldVisualState();
}

class _DelayedHoldVisualState extends State<_DelayedHoldVisual> {
  Timer? _revealTimer;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    if (widget.visible) _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant _DelayedHoldVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;

    if (widget.visible) {
      _scheduleReveal();
    } else {
      _revealTimer?.cancel();
      _revealTimer = null;
      _isVisible = false;
    }
  }

  void _scheduleReveal() {
    _revealTimer?.cancel();
    _revealTimer = Timer(_lockGuideRevealDelay, () {
      if (!mounted || !widget.visible) return;
      setState(() => _isVisible = true);
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isVisible);
}

class _MicSoundPulse extends StatefulWidget {
  const _MicSoundPulse({required this.targetLevel});

  final double targetLevel;

  @override
  State<_MicSoundPulse> createState() => _MicSoundPulseState();
}

class _MicSoundPulseState extends State<_MicSoundPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _frameController;
  double _displayLevel = 0;
  double _lastPhase = 0;

  @override
  void initState() {
    super.initState();
    _frameController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _frameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _frameController,
      builder: (context, child) {
        final phase = _frameController.value;
        var phaseDelta = phase - _lastPhase;
        if (phaseDelta < 0) phaseDelta += 1;
        _lastPhase = phase;

        final elapsedSeconds = (phaseDelta * 2.2).clamp(0.0, 0.05);
        final target = widget.targetLevel.clamp(0.0, 1.0);
        final timeConstant = target > _displayLevel ? 0.22 : 0.34;
        final blend = 1 - math.exp(-elapsedSeconds / timeConstant);
        _displayLevel += (target - _displayLevel) * blend;
        if (_displayLevel < 0.002) _displayLevel = 0;

        final idleBreath = 0.012 + (0.006 * math.sin(phase * math.pi * 2));

        final rawLevel = math.max(_displayLevel, idleBreath);

        final visualLevel = rawLevel <= 0.3
            ? rawLevel
            : 0.3 + ((rawLevel - 0.3) * 0.55);

        return CustomPaint(
          size: const Size.square(52),
          painter: _MicWavePainter(
            level: visualLevel,
            phase: phase,
            color: _recordingWaveColor,
          ),
        );
      },
    );
  }
}

class _MicWavePainter extends CustomPainter {
  const _MicWavePainter({
    required this.level,
    required this.phase,
    required this.color,
  });

  final double level;
  final double phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    _drawBlob(
      canvas,
      center: center,
      radius: 44 + (level * 14),
      wobble: 2 + (level * 7),
      phase: phase * math.pi * 2,
      pointCount: 24,
      color: color.withValues(alpha: 0.30 + (level * 0.05)),
    );

    _drawBlob(
      canvas,
      center: center,
      radius: 42 + (level * 16),
      wobble: 2.5 + (level * 8),
      phase: -phase * math.pi * 2,
      pointCount: 24,
      color: AppColors.white.withValues(alpha: 0.1 + (level * 0.05)),
    );

    _drawBlob(
      canvas,
      center: center,
      radius: 40 + (level * 20),
      wobble: 2 + (level * 9),

      phase: phase * math.pi * 4,

      pointCount: 24,
      color: color.withValues(alpha: 0.30 + (level * 0.05)),
    );
  }

  void _drawBlob(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double wobble,
    required double phase,
    required int pointCount,
    required Color color,
  }) {
    final points = List<Offset>.generate(pointCount, (index) {
      final angle = (index / pointCount) * math.pi * 2;
      final variation =
          math.sin((angle * 3) + phase) * wobble +
          math.cos((angle * 5) - (phase * 0.72)) * wobble * 0.42;
      final pointRadius = radius + variation;
      return Offset(
        center.dx + (math.cos(angle) * pointRadius),
        center.dy + (math.sin(angle) * pointRadius),
      );
    });

    final path = Path();
    final firstMidpoint = Offset.lerp(points.last, points.first, 0.5)!;
    path.moveTo(firstMidpoint.dx, firstMidpoint.dy);
    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final next = points[(index + 1) % points.length];
      final midpoint = Offset.lerp(point, next, 0.5)!;
      path.quadraticBezierTo(point.dx, point.dy, midpoint.dx, midpoint.dy);
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MicWavePainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.phase != phase ||
        oldDelegate.color != color;
  }
}

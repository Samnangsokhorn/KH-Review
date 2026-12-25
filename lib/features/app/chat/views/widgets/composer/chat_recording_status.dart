import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/voice_waveform.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

const chatRecordingEntranceDuration = Duration(milliseconds: 380);
const _recordingMicCenterOverlap = 30.0;
const _recordingGestureTransitionDuration = Duration(milliseconds: 80);
const _recordingExpansionStart = 0.18;
const _recordingExpansionEnd = 0.84;

class ChatRecordingDeleteTarget extends StatefulWidget {
  const ChatRecordingDeleteTarget({super.key, required this.controller});

  final VoiceRecordController controller;

  @override
  State<ChatRecordingDeleteTarget> createState() =>
      _ChatRecordingDeleteTargetState();
}

class _ChatRecordingDeleteTargetState extends State<ChatRecordingDeleteTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _impactController = AnimationController(
    vsync: this,
    duration: VoiceRecordController.deleteImpactDuration,
  );

  bool _impactStarted = false;

  @override
  void dispose() {
    _impactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: chatRecordingEntranceDuration,
      curve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
      builder: (context, entranceProgress, child) {
        return Opacity(
          opacity: entranceProgress,
          child: Transform.scale(
            scale: 0.6 + (0.4 * entranceProgress),
            child: child,
          ),
        );
      },
      child: Obx(() {
        final controller = widget.controller;
        final deleting = controller.isDeleting.value;
        final preparing = controller.isDeletePreparing.value;
        final impact = controller.isDeleteImpact.value;
        if (impact && !_impactStarted) {
          _impactStarted = true;
          _impactController.forward();
        }
        final cancelProgress = deleting || preparing || impact
            ? 1.0
            : (-controller.dragX / controller.cancelThreshold).clamp(0.0, 1.0);

        return TweenAnimationBuilder<double>(
          tween: Tween(end: cancelProgress),
          duration: _recordingGestureTransitionDuration,
          curve: Curves.easeOut,
          builder: (context, progress, _) {
            final deleteAnimation = _recordingDeleteProgress(progress);
            final binBackgroundProgress = _recordingBinBackgroundProgress(
              progress,
            );

            return AnimatedBuilder(
              animation: _impactController,
              builder: (context, _) {
                final completionProgress = _impactController.value;
                final impactFadeProgress = Curves.easeInOut.transform(
                  ((completionProgress - 0.12) / 0.88).clamp(0.0, 1.0),
                );
                final lidCloseProgress = _impactStarted
                    ? ((completionProgress - 0.35) / 0.65).clamp(0.0, 1.0)
                    : 0.0;
                return Opacity(
                  key: const ValueKey('recording-delete-impact-opacity'),
                  opacity: 1 - impactFadeProgress,
                  child: _RecordingDeleteButton(
                    controller: controller,
                    deleting: deleting || preparing,
                    deleteReady:
                        controller.nearCancel ||
                        deleting ||
                        preparing ||
                        impact,
                    deleteAnimation: deleteAnimation,
                    binBackgroundProgress: binBackgroundProgress,
                    lidCloseProgress: lidCloseProgress,
                  ),
                );
              },
            );
          },
        );
      }),
    );
  }
}

class ChatRecordingDuration extends StatelessWidget {
  const ChatRecordingDuration({super.key, required this.controller});

  final VoiceRecordController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => IgnorePointer(
        child: AnimatedOpacity(
          key: const ValueKey('recording-duration-opacity'),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          opacity: controller.isRecording.value ? 1 : 0,
          child: Center(
            child: ChatBlurryBackground(
              blurSigma: 1.5,
              borderRadius: BorderRadius.circular(13),
              child: DecoratedBox(
                key: const ValueKey('recording-duration'),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    controller.formattedDuration,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordingDeleteButton extends StatelessWidget {
  const _RecordingDeleteButton({
    required this.controller,
    required this.deleting,
    required this.deleteReady,
    required this.deleteAnimation,
    required this.binBackgroundProgress,
    required this.lidCloseProgress,
  });

  final VoiceRecordController controller;
  final bool deleting;
  final bool deleteReady;
  final double deleteAnimation;
  final double binBackgroundProgress;
  final double lidCloseProgress;

  @override
  Widget build(BuildContext context) {
    final liftProgress = Curves.easeOutCubic.transform(
      (deleteAnimation / 0.30).clamp(0.0, 1.0),
    );
    final openProgress =
        liftProgress -
        (liftProgress * Curves.easeInCubic.transform(lidCloseProgress));
    final borderColor =
        Theme.of(context).textTheme.displayMedium?.color ?? AppColors.black;
    final cardColor = Theme.of(context).cardColor;
    final binBackgroundColor = Color.lerp(
      cardColor.withValues(alpha: 0.7),
      cardColor,
      binBackgroundProgress,
    )!;
    final binIconColor = deleteReady ? AppColors.red : borderColor;

    return IgnorePointer(
      ignoring: deleting,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.cancel(fromDeleteButton: true),
        child: Semantics(
          button: true,
          label: LocaleKeys.deleteVoiceRecording.tr,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: 0.1 * (1 - binBackgroundProgress),
                  ),
                  blurRadius: 8 + (deleteAnimation * 12),
                  spreadRadius: deleteAnimation * 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SizedBox.square(
              dimension: ChatLayout.composerControlSize(context),
              child: CustomPaint(
                painter: _DeleteBinBackgroundPainter(
                  backgroundColor: binBackgroundColor,
                ),
                child: Center(
                  child: _AnimatedDeleteBinIcon(
                    openProgress: openProgress,
                    color: binIconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteBinBackgroundPainter extends CustomPainter {
  const _DeleteBinBackgroundPainter({required this.backgroundColor});

  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;
    canvas.drawCircle(center, radius, Paint()..color = backgroundColor);
  }

  @override
  bool shouldRepaint(covariant _DeleteBinBackgroundPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor;
  }
}

class _AnimatedDeleteBinIcon extends StatelessWidget {
  const _AnimatedDeleteBinIcon({
    required this.openProgress,
    required this.color,
  });

  final double openProgress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 19,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRect(
              clipper: _DeleteBinBodyClipper(),
              child: SvgWidget(
                svg: AssetSVG.chatVoiceDelete,
                width: 16,
                height: 19,
                color: color,
              ),
            ),
          ),
          Positioned.fill(
            child: Transform.translate(
              offset: Offset(-0.4 * openProgress, -2.2 * openProgress),
              child: Transform.rotate(
                angle: -0.3 * openProgress,
                alignment: const Alignment(-0.8, -0.5),
                child: ClipRect(
                  clipper: _DeleteBinLidClipper(),
                  child: SvgWidget(
                    svg: AssetSVG.chatVoiceDelete,
                    width: 16,
                    height: 19,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteBinBodyClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 5.5, size.width, size.height);

  @override
  bool shouldReclip(covariant _DeleteBinBodyClipper oldClipper) => false;
}

class _DeleteBinLidClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width, 6.1);

  @override
  bool shouldReclip(covariant _DeleteBinLidClipper oldClipper) => false;
}

class ChatRecordingStatus extends StatelessWidget {
  const ChatRecordingStatus({
    super.key,
    required this.controller,
    this.dockToReply = false,
  });

  final VoiceRecordController controller;
  final bool dockToReply;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final deleting = controller.isDeleting.value;
      final exiting = controller.isExitAnimating;
      final contentDeleted =
          deleting ||
          controller.isDeleteImpact.value ||
          controller.isDeleteSettling.value;

      final cancelProgress = deleting
          ? 1.0
          : (-controller.dragX / controller.cancelThreshold).clamp(0.0, 1.0);
      final lockedLayout = controller.isLocked.value;
      final targetProgress = cancelProgress;
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: chatRecordingEntranceDuration,
        curve: Curves.linear,
        builder: (context, entranceProgress, _) {
          final geometryProgress = Curves.easeOutCubic.transform(
            ((entranceProgress - _recordingExpansionStart) /
                    (_recordingExpansionEnd - _recordingExpansionStart))
                .clamp(0.0, 1.0),
          );

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: exiting ? 1.0 : 0.0),
            duration: VoiceRecordController.releaseTransitionDuration,
            curve: Curves.easeInOutCubic,
            builder: (context, releaseProgress, _) {
              return TweenAnimationBuilder<double>(
                tween: Tween(end: lockedLayout ? 1 : 0),
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOutCubic,
                builder: (context, lockProgress, child) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final shapeProgress =
                          geometryProgress * (1 - releaseProgress);

                      final micOverlap =
                          _recordingMicCenterOverlap *
                          shapeProgress *
                          (1 - lockProgress);
                      final bubbleTravel =
                          (constraints.maxWidth +
                                  micOverlap -
                                  (ChatLayout.composerControlSize(context) / 2))
                              .clamp(0.0, double.infinity);

                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: targetProgress),
                        duration: deleting
                            ? VoiceRecordController.deleteTravelDuration
                            : _recordingGestureTransitionDuration,
                        curve: Curves.easeInOutCubic,
                        builder: (context, animatedCancelProgress, child) {
                          final backingConnectionProgress =
                              _recordingBackingConnectionProgress(
                                animatedCancelProgress,
                              );
                          final foregroundConnectionProgress =
                              _recordingForegroundConnectionProgress(
                                animatedCancelProgress,
                              );
                          final releaseInsetProgress = 1 - releaseProgress;
                          final restingLeftInset =
                              (ChatLayout.composerControlSize(context) +
                                  ChatLayout.composerControlGap) *
                              geometryProgress *
                              releaseInsetProgress;
                          final connectedLeftInset =
                              2 * geometryProgress * releaseInsetProgress;
                          final backingLeftInset =
                              restingLeftInset -
                              ((restingLeftInset - connectedLeftInset) *
                                  backingConnectionProgress);
                          final foregroundLeftInset =
                              restingLeftInset -
                              ((restingLeftInset - connectedLeftInset) *
                                  foregroundConnectionProgress);
                          final backingFacingRadius =
                              ChatLayout.composerControlRadius(context);
                          final foregroundFacingRadius =
                              backingFacingRadius - 2;
                          final cardColor = Theme.of(context).cardColor;
                          final backingMergeProgress =
                              controller.isTapRecording.value
                              ? 0.0
                              : backingConnectionProgress;
                          final backingColor = Color.lerp(
                            cardColor.withValues(alpha: 0.7),
                            cardColor,
                            backingMergeProgress,
                          )!;
                          final backgroundColor = Theme.of(
                            context,
                          ).primaryColor;

                          return SizedBox(
                            height: ChatLayout.composerControlSize(context),
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.centerLeft,
                              children: [
                                Positioned(
                                  key: const ValueKey(
                                    'recording-backing-layer',
                                  ),
                                  left: backingLeftInset,
                                  top: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: backingColor,
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(
                                          backingFacingRadius,
                                        ),
                                        right: Radius.circular(
                                          backingFacingRadius,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  key: const ValueKey(
                                    'recording-foreground-layer',
                                  ),
                                  left: foregroundLeftInset + 2,
                                  top: 2,
                                  right: 2,
                                  bottom: 2,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: backgroundColor,
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(
                                          foregroundFacingRadius,
                                        ),
                                        right: Radius.circular(
                                          foregroundFacingRadius,
                                        ),
                                      ),
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  width: constraints.maxWidth + micOverlap,
                                  height: ChatLayout.composerControlSize(
                                    context,
                                  ),
                                  child: ClipPath(
                                    clipper: _RecordingBubbleClipper(
                                      leftInset: foregroundLeftInset + 2,
                                      facingRadius: foregroundFacingRadius,
                                      verticalInset: 2,
                                      rightInset: 2,
                                    ),
                                    child: _RecordingBubbleContent(
                                      controller: controller,
                                      lockProgress: lockProgress,
                                      showCancel: entranceProgress >= 1,
                                      connectionProgress:
                                          foregroundConnectionProgress,
                                      deleting: contentDeleted,
                                      waveTravel: bubbleTravel,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      );
    });
  }
}

double _recordingBackingConnectionProgress(double cancelProgress) {
  final progress =
      ((cancelProgress - _recordingBackingStartFraction) /
              _recordingBackingTransitionFraction)
          .clamp(0.0, 1.0);
  return Curves.easeInOutCubic.transform(progress);
}

double _recordingForegroundConnectionProgress(double cancelProgress) {
  final progress =
      ((cancelProgress - _recordingForegroundStartFraction) /
              _recordingForegroundTransitionFraction)
          .clamp(0.0, 1.0);
  return Curves.easeInOutCubic.transform(progress);
}

double _recordingBinBackgroundProgress(double cancelProgress) {
  final progress =
      ((cancelProgress - _recordingBinBackgroundStartFraction) /
              _recordingBinBackgroundTransitionFraction)
          .clamp(0.0, 1.0);
  return Curves.easeInOutCubic.transform(progress);
}

double _recordingDeleteProgress(double cancelProgress) {
  return ((cancelProgress - _recordingForegroundStartFraction) /
          _recordingForegroundTransitionFraction)
      .clamp(0.0, 1.0);
}

const _recordingBackingStartFraction = 0.18;
const _recordingBackingTransitionFraction = 0.12;
const _recordingForegroundStartFraction = 0.30;
const _recordingForegroundTransitionFraction = 0.16;
const _recordingBinBackgroundStartFraction =
    VoiceRecordController.cancelReadyFraction;
const _recordingBinBackgroundTransitionFraction = 0.08;

class _RecordingBubbleClipper extends CustomClipper<Path> {
  const _RecordingBubbleClipper({
    required this.leftInset,
    required this.facingRadius,
    this.verticalInset = 0,
    this.rightInset = 0,
  });

  final double leftInset;
  final double facingRadius;
  final double verticalInset;
  final double rightInset;

  @override
  Path getClip(Size size) {
    final bounds = Rect.fromLTRB(
      leftInset.clamp(0.0, size.width),
      verticalInset,
      math.max(leftInset, size.width - rightInset),
      size.height - verticalInset,
    );
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        bounds,
        topLeft: Radius.circular(facingRadius),
        bottomLeft: Radius.circular(facingRadius),
        topRight: Radius.circular(facingRadius),
        bottomRight: Radius.circular(facingRadius),
      ),
    );
  }

  @override
  bool shouldReclip(covariant _RecordingBubbleClipper oldClipper) {
    return oldClipper.leftInset != leftInset ||
        oldClipper.facingRadius != facingRadius ||
        oldClipper.verticalInset != verticalInset ||
        oldClipper.rightInset != rightInset;
  }
}

class _RecordingBubbleContent extends StatelessWidget {
  const _RecordingBubbleContent({
    required this.controller,
    required this.lockProgress,
    required this.showCancel,
    required this.connectionProgress,
    required this.deleting,
    required this.waveTravel,
  });

  final VoiceRecordController controller;
  final double lockProgress;
  final bool showCancel;
  final double connectionProgress;
  final bool deleting;
  final double waveTravel;

  @override
  Widget build(BuildContext context) {
    // final cardColor = Theme.of(context).cardColor;
    const cancelWidth = 60.0;
    const cancelWaveGap = 6.0;
    final tapRecording = controller.isTapRecording.value;
    final cancelVisibility = tapRecording ? 0.0 : 1 - lockProgress;
    final unlockedLeftPadding = 52 - (28 * connectionProgress);
    final leftPadding =
        unlockedLeftPadding + ((72 - unlockedLeftPadding) * lockProgress);
    final rightPadding = 6 + (10 * lockProgress);
    final liveRightGap = 50 - (43 * lockProgress);
    final cancelColor =
        controller.nearCancel ||
            controller.isDeletePreparing.value ||
            controller.isDeleting.value
        ? Color(0xFFE05454)
        : AppColors.white;

    return Padding(
      padding: EdgeInsets.only(left: leftPadding, right: rightPadding),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: deleting ? 1 : 0),
        duration: deleting
            ? VoiceRecordController.deleteTravelDuration
            : Duration.zero,
        curve: Curves.easeInOutCubic,
        builder: (context, travelProgress, child) {
          return IgnorePointer(
            ignoring: travelProgress == 1,
            child: Opacity(
              key: const ValueKey('recording-delete-travel-opacity'),
              opacity: 1 - travelProgress,
              child: Transform.translate(
                offset: Offset(-waveTravel * travelProgress, 0),
                child: child,
              ),
            ),
          );
        },
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              child: Obx(
                () => VoiceWaveform(
                  samples: List<int>.of(controller.recordingWaveform),
                  progress: 1,
                  height: 30,
                  live: true,
                  activeColor: AppColors.white.withValues(alpha: 0.7),
                  inactiveColor: AppColors.white.withValues(alpha: 0.35),
                  liveRightGap: liveRightGap,
                ),
              ),
            ),
            SizedBox(width: cancelWaveGap * cancelVisibility),
            ClipRect(
              child: Align(
                key: const ValueKey('recording-cancel-entrance-width'),
                alignment: Alignment.centerLeft,
                widthFactor: cancelVisibility,
                child: tapRecording
                    ? const SizedBox.shrink()
                    : IgnorePointer(
                        ignoring: lockProgress > 0 || !showCancel,
                        child: AnimatedOpacity(
                          key: const ValueKey(
                            'recording-cancel-entrance-opacity',
                          ),
                          duration: const Duration(milliseconds: 120),
                          curve: Curves.easeOut,
                          opacity: showCancel ? 1 : 0,
                          child: Opacity(
                            opacity: cancelVisibility,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: controller.cancel,
                              child: SizedBox(
                                width: cancelWidth,
                                height: 36,
                                child: showCancel
                                    ? _AnimatedRecordingCancel(
                                        color: cancelColor,
                                      )
                                    : const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedRecordingCancel extends StatefulWidget {
  const _AnimatedRecordingCancel({required this.color});

  final Color color;

  @override
  State<_AnimatedRecordingCancel> createState() =>
      _AnimatedRecordingCancelState();
}

class _AnimatedRecordingCancelState extends State<_AnimatedRecordingCancel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final phase = _controller.value;
        final directionProgress = phase <= 0.5 ? phase * 2 : (1 - phase) * 2;
        final motion = Curves.easeInOut.transform(directionProgress);
        final animatedColor = Color.lerp(
          widget.color,
          AppColors.white,
          motion,
        )!;

        return Opacity(
          opacity: 1 - (motion * 0.8),
          child: Transform.translate(
            offset: Offset(4 * (1 - motion), 0),
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chevron_left_rounded,
                  size: 16,
                  color: animatedColor,
                ),
                AppText(
                  text: LocaleKeys.chatCancel.tr,
                  color: animatedColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  enableResponsive: false,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

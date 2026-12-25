import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/view_models/chat_voice_playback_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/voice_waveform.dart';
import 'package:travel_project/core/utils/extension/duration_extension.dart';

class VoiceMessageBubble extends StatelessWidget {
  const VoiceMessageBubble({
    super.key,
    required this.message,
    required this.attachment,
    required this.isMine,
  });

  final ChatMessage message;
  final MessageAttachment attachment;
  final bool isMine;

  Duration get _declaredDuration =>
      Duration(milliseconds: attachment.durationMs ?? 0);

  @override
  Widget build(BuildContext context) {
    final controller = ChatVoicePlaybackController.find;
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = isMine ? Colors.white : colorScheme.primary;
    final inactiveColor = activeColor.withValues(alpha: 0.3);
    final buttonBackground = isMine ? Colors.white : colorScheme.primary;
    final buttonForeground = isMine ? colorScheme.primary : Colors.white;

    return Obx(() {
      final isCurrent =
          controller.currentMessageId.value == message.clientMessageId;
      final currentPosition = isCurrent
          ? controller.position.value
          : Duration.zero;
      final currentDuration =
          isCurrent && controller.duration.value > Duration.zero
          ? controller.duration.value
          : _declaredDuration;
      final progress = currentDuration.inMilliseconds <= 0
          ? 0.0
          : (currentPosition.inMilliseconds / currentDuration.inMilliseconds)
                .clamp(0.0, 1.0);
      final isLoading = isCurrent && controller.isLoading.value;
      final isPlaying = isCurrent && controller.isPlaying.value;
      final remainingDuration = currentDuration > currentPosition
          ? currentDuration - currentPosition
          : Duration.zero;

      return SizedBox(
        width: 250,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _VoicePlayButton(
              isPlaying: isPlaying,
              isLoading: isLoading,
              backgroundColor: buttonBackground,
              foregroundColor: buttonForeground,
              pulseColor: isMine ? Colors.white : colorScheme.primary,
              onPressed: () => controller.toggleMessage(message),
            ),
            const Gap(3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  VoiceWaveform(
                    samples: attachment.waveform,
                    progress: progress,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    onSeek: isCurrent ? controller.seek : null,
                  ),
                  const Gap(2),
                  Text(
                    remainingDuration.formattedTime,
                    style: TextStyle(
                      color: activeColor.withValues(alpha: 0.78),
                      fontSize: 11,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _VoicePlayButton extends StatefulWidget {
  const _VoicePlayButton({
    required this.isPlaying,
    required this.isLoading,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.pulseColor,
    required this.onPressed,
  });

  final bool isPlaying;
  final bool isLoading;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color pulseColor;
  final VoidCallback onPressed;

  @override
  State<_VoicePlayButton> createState() => _VoicePlayButtonState();
}

class _VoicePlayButtonState extends State<_VoicePlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _VoicePlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) _syncAnimation();
  }

  void _syncAnimation() {
    if (widget.isPlaying) {
      _pulseController.repeat();
    } else {
      _pulseController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.isPlaying)
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: List.generate(3, (index) {
                      final phase = (_pulseController.value + index / 3) % 1;
                      // Fade via color alpha instead of an Opacity layer.
                      return Transform.scale(
                        scale: 0.8 + (phase * 0.55),
                        child: SizedBox.square(
                          dimension: 42,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.pulseColor.withValues(
                                alpha: widget.pulseColor.a * (1 - phase) * 0.24,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          Material(
            color: widget.backgroundColor,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.isLoading ? null : widget.onPressed,
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: widget.isLoading
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: widget.foregroundColor,
                          ),
                        )
                      : Icon(
                          widget.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: widget.foregroundColor,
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

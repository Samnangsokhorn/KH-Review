import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:travel_project/features/app/chat/services/chat_message_clipboard_service.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_pasted_media_dialog.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/chat_asset_picker_result.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/models/chat_sticker.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_asset_picker_view.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_location_picker_dialog.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/keyboard_inset_builder.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/adaptive_chat_composer_backdrop.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_message_preview.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_input.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_picker_panel.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_recording_status.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/compose_action.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/voice_chat_button.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/chat_attachment_type.dart';

import '../../../../../../core/utils/responsive_utils.dart';

const _recordingStatusExitDuration =
    VoiceRecordController.recordingStatusExitDuration;
const _composeActionsTransitionDuration = Duration(milliseconds: 250 + 180);
const _composeActionsEnterStart = 250 / (250 + 180);
const _recordingExpansionStart = 0.18;
const _composerActionSwitchDuration = Duration(milliseconds: 320);
const _composerActionSwitchStart = 0.42;

bool _areComposeActionsCollapsed(ChatController controller) {
  return (controller.isComposing.value || controller.isComposerPickerVisible) &&
      !controller.areComposeActionsExpanded.value;
}

Animation<double> _composeActionsOpacity(Animation<double> animation) {
  return CurvedAnimation(
    parent: animation,
    curve: const Interval(_composeActionsEnterStart, 1, curve: Curves.easeOut),
    reverseCurve: const Interval(0.65, 1, curve: Curves.easeIn),
  );
}

Widget _composerActionZoomTransition(
  Widget child,
  Animation<double> animation,
) {
  final scale = Tween<double>(begin: 0.22, end: 1).animate(
    CurvedAnimation(
      parent: animation,
      curve: const Interval(
        _composerActionSwitchStart,
        1,
        curve: Curves.easeOutCubic,
      ),
    ),
  );
  final opacity = CurvedAnimation(
    parent: animation,
    curve: const Interval(
      _composerActionSwitchStart,
      0.70,
      curve: Curves.easeOut,
    ),
  );

  return FadeTransition(
    opacity: opacity,
    child: ScaleTransition(
      scale: scale,
      alignment: Alignment.center,
      child: child,
    ),
  );
}

class MessageCompose extends GetView<ChatAssetPickerController> {
  const MessageCompose({super.key});

  static const double baseOverlayExtent = 44;
  static const double replyOverlayExtent = 52;
  static const double _extraBottomSpacing = 6;
  static const double _keyboardSpacingTransitionExtent = 96;

  static double bottomSpacing(BuildContext context, double keyboardHeight) {
    final idleSpacing = math.max(MediaQuery.viewPaddingOf(context).bottom, 12);
    final keyboardProgress = (keyboardHeight / _keyboardSpacingTransitionExtent)
        .clamp(0.0, 1.0);
    return idleSpacing +
        ((8 - idleSpacing) * keyboardProgress) +
        (ResponsiveUtils.isLargePhone ? 0 : _extraBottomSpacing);
  }

  @override
  Widget build(BuildContext context) {
    final chatController = ChatController.find;

    return GetX<VoiceRecordController>(
      autoRemove: false,
      builder: (voiceController) {
        final lockedDeleteAnimating =
            !voiceController.isTapRecording.value &&
            voiceController.isLocked.value &&
            !voiceController.isDeleteSettling.value &&
            (voiceController.isDeletePreparing.value ||
                voiceController.isDeleting.value ||
                voiceController.isDeleteImpact.value);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              key: const ValueKey('composer-backdrop'),
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: const _KeyboardAwareComposerBackdrop(),
            ),
            _KeyboardAwareComposerPadding(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    // padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                    padding: .symmetric(
                      horizontal: ChatLayout.composerHorizontalPadding(context),
                    ),
                    child: Obx(() {
                      final replyingTo = chatController.replyingTo.value;
                      final replyToVisible = replyingTo != null;

                      final hasReply = chatController.replyingTo.value != null;

                      final double composePadding = replyToVisible ? 5 : 0;
                      // final double composePadding = replyToVisible ? 4 : 0;

                      return Stack(
                        key: const ValueKey('composer-controls-stack'),
                        clipBehavior: Clip.none,
                        alignment: Alignment.bottomLeft,
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,

                            left: 0,
                            right: 0,
                            top: 0,
                            bottom: 0,

                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              reverseDuration: const Duration(
                                milliseconds: 180,
                              ),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,

                              layoutBuilder: (currentChild, previousChildren) {
                                return Stack(
                                  fit: StackFit.expand,
                                  clipBehavior: Clip.none,
                                  children: [
                                    ...previousChildren,
                                    if (currentChild != null) currentChild,
                                  ],
                                );
                              },

                              child: replyToVisible
                                  ? ChatBlurryBackground(
                                      key: const ValueKey(
                                        'recording-reply-preview',
                                      ),
                                      borderRadius: BorderRadius.circular(26),
                                      // blurSigma: 10,
                                      blurSigma: 14,
                                      tint: Theme.of(
                                        context,
                                        // ).cardColor.withValues(alpha: 0.62),
                                      ).cardColor.withValues(alpha: 0.40),
                                      reduceOnLowEndDevices: true,
                                      reducedTint: Theme.of(
                                        context,
                                      ).cardColor.withValues(alpha: 0.7),

                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          top: 8,
                                          bottom:
                                              ChatLayout.composerControlSize(
                                                context,
                                              ) +
                                              ChatLayout.composerControlGap,
                                        ),
                                        child: ChatComposerMessagePreview(
                                          message: replyingTo,
                                          onClose: chatController.cancelReply,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey(
                                        'hidden-recording-reply-preview',
                                      ),
                                    ),
                            ),
                          ),

                          AnimatedPadding(
                            duration: replyToVisible
                                ? const Duration(milliseconds: 180)
                                : const Duration(milliseconds: 360),
                            curve: replyToVisible
                                ? Curves.easeOutCubic
                                : const Interval(
                                    0.5,
                                    1,
                                    curve: Curves.easeOutCubic,
                                  ),
                            padding: .fromLTRB(
                              composePadding,
                              composePadding + 4,
                              composePadding,
                              composePadding,
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.bottomLeft,
                              children: [
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: lockedDeleteAnimating ? 1.0 : 0.0,
                                  ),
                                  duration: lockedDeleteAnimating
                                      ? VoiceRecordController
                                                .deletePreparationDuration +
                                            VoiceRecordController
                                                .deleteTravelDuration
                                      : Duration.zero,
                                  curve: Curves.easeInOutCubic,
                                  builder: (context, deleteProgress, child) {
                                    const visibleLeft = 55.0;

                                    final travelProgress = Curves.easeInOutCubic
                                        .transform(
                                          (deleteProgress / 0.35).clamp(
                                            0.0,
                                            1.0,
                                          ),
                                        );

                                    final leftRadiusProgress = Curves
                                        .easeInOutCubic
                                        .transform(
                                          ((deleteProgress - 0.35) / 0.10)
                                              .clamp(0.0, 1.0),
                                        );
                                    final leftRadius =
                                        20.0 * (1.0 - leftRadiusProgress);

                                    final feedProgress = Curves.easeInCubic
                                        .transform(
                                          ((deleteProgress - 0.45) / 0.55)
                                              .clamp(0.0, 1.0),
                                        );

                                    final binCenterX =
                                        ChatLayout.composerControlSize(
                                          context,
                                        ) /
                                        2;

                                    final travelDistance =
                                        visibleLeft - binCenterX;

                                    final travelX =
                                        -travelDistance * travelProgress;
                                    final clipLeft =
                                        binCenterX * leftRadiusProgress;

                                    return LayoutBuilder(
                                      builder: (context, constraints) {
                                        final feedDistance =
                                            (constraints.maxWidth - visibleLeft)
                                                .clamp(0.0, double.infinity);
                                        final translateX =
                                            travelX -
                                            (feedDistance * feedProgress);

                                        return ClipPath(
                                          clipBehavior: lockedDeleteAnimating
                                              ? Clip.antiAlias
                                              : Clip.none,
                                          clipper: _RecordingIntoBinClipper(
                                            left: clipLeft,
                                            widthFactor: 1,
                                            leftRadius: leftRadius,
                                            rightRadius: 0,
                                          ),
                                          child: Transform.translate(
                                            offset: Offset(translateX, 0),
                                            child: child,
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: AnimatedPadding(
                                    key: const ValueKey(
                                      'recording-reply-space',
                                    ),
                                    duration: Duration(
                                      milliseconds: hasReply ? 140 : 180,
                                    ),
                                    curve: Curves.easeInOutCubic,
                                    padding: EdgeInsets.only(
                                      top: hasReply ? replyOverlayExtent : 0,
                                    ),
                                    child: Row(
                                      crossAxisAlignment: .end,
                                      children: [
                                        GetX<VoiceRecordController>(
                                          builder: (voiceController) {
                                            final recording = voiceController
                                                .isRecording
                                                .value;
                                            final exiting =
                                                voiceController.isExitAnimating;
                                            final lockedDeleteSettling =
                                                voiceController
                                                    .isLockedDeleteSettling;
                                            final actionsSuppressed =
                                                recording ||
                                                lockedDeleteAnimating;

                                            final hideActions =
                                                _areComposeActionsCollapsed(
                                                  chatController,
                                                );

                                            return TweenAnimationBuilder<
                                              double
                                            >(
                                              tween: Tween<double>(
                                                end: actionsSuppressed
                                                    ? 1.0
                                                    : 0.0,
                                              ),
                                              duration: lockedDeleteSettling
                                                  ? VoiceRecordController
                                                        .deleteComposerReturnDuration
                                                  : exiting
                                                  ? VoiceRecordController
                                                        .releaseTransitionDuration
                                                  : chatRecordingEntranceDuration,
                                              curve: exiting
                                                  ? Curves.easeInOutCubic
                                                  : Curves.linear,
                                              builder: (context, recordProgress, _) {
                                                final exitIconProgress = Curves
                                                    .easeInOutCubic
                                                    .transform(
                                                      (recordProgress / 0.34)
                                                          .clamp(0.0, 1.0),
                                                    );

                                                final widthProgress = Curves
                                                    .easeOutCubic
                                                    .transform(
                                                      ((recordProgress -
                                                                  _recordingExpansionStart) /
                                                              (1 -
                                                                  _recordingExpansionStart))
                                                          .clamp(0.0, 1.0),
                                                    );

                                                final remainingActionWidth =
                                                    1.0 - widthProgress;
                                                final iconScale = exiting
                                                    ? 1.0 - exitIconProgress
                                                    : math
                                                          .pow(
                                                            remainingActionWidth,
                                                            1.35,
                                                          )
                                                          .toDouble();

                                                final widthFactor = exiting
                                                    ? 1.0 - recordProgress
                                                    : 1.0 - widthProgress;

                                                return IgnorePointer(
                                                  ignoring:
                                                      recordProgress > 0.01,
                                                  child: Align(
                                                    key: const ValueKey(
                                                      'compose-actions-width',
                                                    ),
                                                    alignment:
                                                        Alignment.centerLeft,

                                                    widthFactor: widthFactor,

                                                    child: ConstrainedBox(
                                                      constraints: BoxConstraints(
                                                        minWidth:
                                                            ChatLayout.composerControlSize(
                                                              context,
                                                            ) +
                                                            ChatLayout
                                                                .composerControlGap,
                                                      ),
                                                      child: AnimatedSwitcher(
                                                        duration:
                                                            actionsSuppressed
                                                            ? _composeActionsTransitionDuration
                                                            : const Duration(
                                                                milliseconds:
                                                                    220,
                                                              ),
                                                        reverseDuration:
                                                            const Duration(
                                                              milliseconds: 160,
                                                            ),
                                                        layoutBuilder:
                                                            (
                                                              currentChild,
                                                              previousChildren,
                                                            ) => Stack(
                                                              alignment: Alignment
                                                                  .centerLeft,
                                                              clipBehavior:
                                                                  Clip.none,
                                                              children: [
                                                                ...previousChildren,
                                                                if (currentChild !=
                                                                    null)
                                                                  currentChild,
                                                              ],
                                                            ),
                                                        transitionBuilder: (child, animation) {
                                                          final isCollapsed =
                                                              child.key ==
                                                              const ValueKey(
                                                                'collapsed-compose-actions',
                                                              );
                                                          final opacity =
                                                              isCollapsed
                                                              ? CurvedAnimation(
                                                                  parent:
                                                                      animation,
                                                                  curve: Curves
                                                                      .easeOutCubic,
                                                                  reverseCurve:
                                                                      Curves
                                                                          .easeInCubic,
                                                                )
                                                              : _composeActionsOpacity(
                                                                  animation,
                                                                );

                                                          return FadeTransition(
                                                            opacity: opacity,
                                                            child: isCollapsed
                                                                ? child
                                                                : AnimatedBuilder(
                                                                    animation:
                                                                        animation,
                                                                    child: Padding(
                                                                      padding:
                                                                          const EdgeInsets.all(
                                                                            0.6,
                                                                          ),
                                                                      child:
                                                                          child,
                                                                    ),
                                                                    builder:
                                                                        (
                                                                          context,
                                                                          child,
                                                                        ) => Align(
                                                                          alignment:
                                                                              Alignment.centerLeft,
                                                                          widthFactor:
                                                                              animation.value,
                                                                          child:
                                                                              child,
                                                                        ),
                                                                  ),
                                                          );
                                                        },
                                                        child: hideActions
                                                            ? Row(
                                                                key: const ValueKey(
                                                                  'collapsed-compose-actions',
                                                                ),
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Transform.scale(
                                                                    scale:
                                                                        iconScale,
                                                                    child: RotatedBox(
                                                                      quarterTurns:
                                                                          3,
                                                                      child: ComposeAction(
                                                                        onTap: chatController
                                                                            .expandComposeActions,
                                                                        svgPath:
                                                                            AssetSVG.arrowDown,
                                                                        offset:
                                                                            const Offset(
                                                                              0,
                                                                              -0.1,
                                                                            ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  const Gap(8),
                                                                ],
                                                              )
                                                            : Row(
                                                                key: const ValueKey(
                                                                  'expanded-compose-actions',
                                                                ),
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Transform.scale(
                                                                    key: const ValueKey(
                                                                      'compose-location-action-scale',
                                                                    ),
                                                                    scale:
                                                                        iconScale,
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    child: ComposeAction(
                                                                      onTap: () {
                                                                        _showLocationDialog(
                                                                          context,
                                                                        );
                                                                      },
                                                                      svgPath:
                                                                          AssetSVG
                                                                              .chatLocationPicker,
                                                                    ),
                                                                  ),

                                                                  const Gap(8),

                                                                  Transform.scale(
                                                                    key: const ValueKey(
                                                                      'compose-attachment-action-scale',
                                                                    ),
                                                                    scale:
                                                                        iconScale,
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    child: ComposeAction(
                                                                      onTap: () {
                                                                        _showBottomSheet(
                                                                          context,
                                                                        );
                                                                      },
                                                                      svgPath:
                                                                          AssetSVG
                                                                              .chatImageWithFile,
                                                                      offset:
                                                                          const Offset(
                                                                            1.3,
                                                                            1,
                                                                          ),
                                                                      iconSize:
                                                                          21,
                                                                    ),
                                                                  ),

                                                                  const Gap(8),
                                                                ],
                                                              ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        ),

                                        Expanded(
                                          child: GetX<VoiceRecordController>(
                                            builder: (voiceController) {
                                              final composerInput = Obx(() {
                                                return ChatComposerInput(
                                                  textController: chatController
                                                      .messageTextController,
                                                  focusNode: chatController
                                                      .messageFocusNode,
                                                  isPickerVisible: chatController
                                                      .isComposerPickerVisible,
                                                  editingMessage: chatController
                                                      .editingMessage
                                                      .value,
                                                  onTap: chatController
                                                      .collapseComposeActions,
                                                  onTogglePicker: chatController
                                                      .toggleComposerPicker,
                                                  onPaste: _handleRichPaste,
                                                  onCancelEdit:
                                                      chatController.cancelEdit,
                                                );
                                              });

                                              final lockedDeleteSettling =
                                                  voiceController
                                                      .isLockedDeleteSettling;
                                              final showRecording =
                                                  voiceController
                                                      .isRecordingLayoutVisible &&
                                                  !lockedDeleteSettling;
                                              final transitionDuration =
                                                  lockedDeleteSettling
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 180,
                                                    );

                                              return Stack(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                clipBehavior: Clip.none,
                                                children: [
                                                  IgnorePointer(
                                                    ignoring: showRecording,
                                                    child: AnimatedOpacity(
                                                      duration:
                                                          transitionDuration,
                                                      curve: Curves.easeOut,
                                                      opacity: showRecording
                                                          ? 0
                                                          : 1,
                                                      child: composerInput,
                                                    ),
                                                  ),
                                                  if (lockedDeleteSettling)
                                                    const SizedBox.shrink(
                                                      key: ValueKey(
                                                        'recording-hidden',
                                                      ),
                                                    )
                                                  else
                                                    AnimatedSwitcher(
                                                      duration:
                                                          transitionDuration,
                                                      reverseDuration:
                                                          _recordingStatusExitDuration,
                                                      switchInCurve:
                                                          Curves.easeOut,
                                                      switchOutCurve:
                                                          Curves.easeIn,
                                                      transitionBuilder:
                                                          (child, animation) {
                                                            return FadeTransition(
                                                              opacity:
                                                                  animation,
                                                              child: child,
                                                            );
                                                          },
                                                      layoutBuilder:
                                                          (
                                                            currentChild,
                                                            previousChildren,
                                                          ) {
                                                            return Stack(
                                                              alignment: Alignment
                                                                  .bottomCenter,
                                                              clipBehavior:
                                                                  Clip.none,
                                                              children: [
                                                                ...previousChildren,
                                                                if (currentChild !=
                                                                    null)
                                                                  currentChild,
                                                              ],
                                                            );
                                                          },
                                                      child: showRecording
                                                          ? _ReactiveChatRecordingStatus(
                                                              key:
                                                                  const ValueKey(
                                                                    'recording',
                                                                  ),
                                                              controller:
                                                                  voiceController,
                                                              chatController:
                                                                  chatController,
                                                            )
                                                          : const SizedBox.shrink(
                                                              key: ValueKey(
                                                                'recording-hidden',
                                                              ),
                                                            ),
                                                    ),
                                                ],
                                              );
                                            },
                                          ),
                                        ),

                                        SizedBox(
                                          width:
                                              ChatLayout.composerControlSize(
                                                context,
                                              ) +
                                              ChatLayout.composerControlGap,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  width: ChatLayout.composerControlSize(
                                    context,
                                  ),
                                  height: ChatLayout.composerControlSize(
                                    context,
                                  ),
                                  child: _ComposerTrailingAction(
                                    chatController: chatController,
                                  ),
                                ),

                                Positioned(
                                  bottom: 9,
                                  left: 0,
                                  right: 0,
                                  child: ChatRecordingDuration(
                                    controller: voiceController,
                                  ),
                                ),

                                Positioned(
                                  left: 0,
                                  bottom: 0,
                                  width: ChatLayout.composerControlSize(
                                    context,
                                  ),
                                  height: ChatLayout.composerControlSize(
                                    context,
                                  ),
                                  child:
                                      voiceController.isRecording.value ||
                                          voiceController
                                              .isDeleteImpact
                                              .value ||
                                          voiceController.isDeleteSettling.value
                                      ? ChatRecordingDeleteTarget(
                                          key: const ValueKey(
                                            'recording-delete-target',
                                          ),
                                          controller: voiceController,
                                        )
                                      : const SizedBox.shrink(
                                          key: ValueKey(
                                            'hidden-recording-delete-target',
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ).withComposerEdgeHitTargets(
                    _ComposerEdgeHitTargets(
                      chatController: chatController,
                      onLocationTap: () => _showLocationDialog(context),
                    ),
                  ),
                  _KeyboardAwareComposerPickerPanel(
                    chatController: chatController,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleRichPaste(BuildContext context) async {
    try {
      final payload = await ChatMessageClipboardService.readPastePayload();
      if (!context.mounted) return;

      if (payload.media.isEmpty) {
        final text = payload.text;
        if (text != null && text.isNotEmpty) _insertTextAtSelection(text);
        return;
      }

      ChatController.find.messageFocusNode.unfocus();
      final result = await showChatPastedMediaDialog(
        context,
        media: payload.media,
        initialCaption: payload.text,
      );
      if (result == null || result.localMedia.isEmpty) return;

      await ChatController.find.addLocalPickedMedia(
        result.localMedia,
        caption: result.caption,
      );
    } catch (error, stackTrace) {
      debugPrint('CHAT_CLIPBOARD: Paste failed: $error');
      debugPrintStack(label: 'CHAT_CLIPBOARD: Paste', stackTrace: stackTrace);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(text: LocaleKeys.couldNotPasteThisClipboardContent),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _insertTextAtSelection(String pastedText) {
    final textController = ChatController.find.messageTextController;
    final value = textController.value;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    final updatedText = value.text.replaceRange(start, end, pastedText);

    textController.value = value.copyWith(
      text: updatedText,
      selection: TextSelection.collapsed(offset: start + pastedText.length),
      composing: TextRange.empty,
    );
  }

  Future<void> _showBottomSheet(BuildContext context) async {
    ChatController.find.closeComposerPicker();
    unawaited(controller.ensureLoaded());
    controller.setPickerVisible(true);

    try {
      final result = await showModalBottomSheet<ChatAssetPickerResult>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return DraggableScrollableSheet(
            initialChildSize: ChatAssetPickerController.initialSheetSize,
            minChildSize: ChatAssetPickerController.minSheetSize,
            maxChildSize: ChatAssetPickerController.maxSheetSize,
            snap: true,
            snapSizes: const [0.60, 0.95],
            expand: false,
            controller: controller.sheetController,
            builder: (context, scrollController) {
              return ChatAssetPickerView(scrollController: scrollController);
            },
          );
        },
      );

      if (result != null && result.hasMedia) {
        if (result.localMedia.isNotEmpty) {
          await ChatController.find.addLocalPickedMedia(
            result.localMedia,
            caption: result.caption,
          );
        } else {
          await ChatController.find.addLocalMediaMessage(
            result.assets,
            caption: result.caption,
          );
        }
      }
    } finally {
      controller.setPickerVisible(false);
      controller.changeAttachmentType(ChatAttachmentType.media);
      controller.discardSelectionDraft();
    }
  }

  Future<void> _showLocationDialog(BuildContext context) async {
    ChatController.find.closeComposerPicker();
    FocusScope.of(context).unfocus();

    final location = await showModalBottomSheet<ChatLocation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const FractionallySizedBox(
          heightFactor: 0.88,
          child: ChatLocationPickerDialog(),
        );
      },
    );

    if (location != null) {
      ChatController.find.addLocalLocationMessage(location);
    }
  }
}

class _ReactiveChatRecordingStatus extends StatelessWidget {
  const _ReactiveChatRecordingStatus({
    super.key,
    required this.controller,
    required this.chatController,
  });

  final VoiceRecordController controller;
  final ChatController chatController;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ChatRecordingStatus(
        controller: controller,
        dockToReply:
            controller.isTapRecording.value &&
            chatController.replyingTo.value != null,
      ),
    );
  }
}

extension _ComposerEdgeHitTargetsExtension on Widget {
  Widget withComposerEdgeHitTargets(Widget edgeHitTargets) {
    return Stack(
      children: [
        this,
        Positioned.fill(child: edgeHitTargets),
      ],
    );
  }
}

class _ComposerEdgeHitTargets extends StatelessWidget {
  const _ComposerEdgeHitTargets({
    required this.chatController,
    required this.onLocationTap,
  });

  final ChatController chatController;
  final VoidCallback onLocationTap;

  @override
  Widget build(BuildContext context) {
    final leadingOuterGap = ChatLayout.composerEdgeOuterGap(
      context,
      leading: true,
    );
    final trailingOuterGap = ChatLayout.composerEdgeOuterGap(
      context,
      leading: false,
    );
    final leadingHitWidth = ChatLayout.composerEdgeHitWidth(
      context,
      outerGap: leadingOuterGap,
    );
    final trailingHitWidth = ChatLayout.composerEdgeHitWidth(
      context,
      outerGap: trailingOuterGap,
    );
    final hitHeight = ChatLayout.composerEdgeHitHeight(context);

    return Obx(() {
      final voiceController = VoiceRecordController.find;
      final hasReply = chatController.replyingTo.value != null;
      final bottom = hasReply ? 5.0 : 0.0;
      final leadingActionDisabled =
          voiceController.isRecording.value ||
          voiceController.isExitAnimating ||
          voiceController.isDeleteAnimationActive;
      final leadingAction = _areComposeActionsCollapsed(chatController)
          ? chatController.expandComposeActions
          : onLocationTap;

      return Stack(
        children: [
          Positioned(
            key: const ValueKey('composer-leading-edge-hit-target'),
            left: leadingOuterGap,
            bottom: bottom,
            width: leadingHitWidth,
            height: hitHeight,
            child: IgnorePointer(
              ignoring: leadingActionDisabled,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: leadingAction,
                ),
              ),
            ),
          ),
          Positioned(
            key: const ValueKey('composer-trailing-edge-hit-target'),
            right: trailingOuterGap,
            bottom: bottom,
            width: trailingHitWidth,
            height: hitHeight,
            child: ExcludeSemantics(
              child: _ComposerTrailingEdgeHitTarget(
                chatController: chatController,
                voiceController: voiceController,
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _ComposerTrailingEdgeHitTarget extends StatelessWidget {
  const _ComposerTrailingEdgeHitTarget({
    required this.chatController,
    required this.voiceController,
  });

  final ChatController chatController;
  final VoiceRecordController voiceController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: chatController.messageTextController,
      builder: (context, value, _) {
        final canSend =
            value.text.trim().isNotEmpty && !voiceController.isRecording.value;

        if (canSend) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: chatController.sendTextMessage,
          );
        }

        return VoiceChatGestureArea(
          controller: voiceController,
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _ComposerTrailingAction extends StatelessWidget {
  const _ComposerTrailingAction({required this.chatController});

  final ChatController chatController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: chatController.messageTextController,
      builder: (context, value, _) {
        return GetBuilder<VoiceRecordController>(
          builder: (voiceController) {
            final hasText = value.text.trim().isNotEmpty;
            final canSend = hasText && !voiceController.isRecording.value;

            return AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : _composerActionSwitchDuration,
              reverseDuration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : _composerActionSwitchDuration,
              transitionBuilder: _composerActionZoomTransition,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  for (final child in previousChildren)
                    ExcludeSemantics(child: IgnorePointer(child: child)),
                  if (currentChild != null) currentChild,
                ],
              ),
              child: canSend
                  ? ComposeAction(
                      key: const ValueKey('composer-send-action'),
                      onTap: chatController.sendTextMessage,
                      svgPath: AssetSVG.chatSend,
                      color: Theme.of(context).primaryColor,
                    )
                  : VoiceChatButton(
                      key: const ValueKey('composer-mic-action'),
                      controller: voiceController,
                    ),
            );
          },
        );
      },
    );
  }
}

class _KeyboardAwareComposerPickerPanel extends StatelessWidget {
  const _KeyboardAwareComposerPickerPanel({required this.chatController});

  final ChatController chatController;

  void _handleStickerSelected(ChatSticker sticker) {
    chatController.addLocalStickerMessage(
      emoji: sticker.emoji,
      url: sticker.url,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final reservePickerSpace = chatController.isComposerPanelReserved;
      final isVisible = chatController.isComposerPickerVisible;
      final showEmojiPicker = chatController.isEmojiPickerVisible.value;

      return KeyboardInsetBuilder(
        builder: (context, keyboardHeight, _) {
          chatController.rememberKeyboardHeight(keyboardHeight);

          return ChatComposerPickerPanel(
            keyboardHeight: keyboardHeight,
            pickerHeight: chatController.composerPickerHeight,
            reservePickerSpace: reservePickerSpace,
            isVisible: isVisible,
            showEmojiPicker: showEmojiPicker,
            textController: chatController.messageTextController,
            onStickerSelected: _handleStickerSelected,
          );
        },
      );
    });
  }
}

class _KeyboardAwareComposerBackdrop extends StatelessWidget {
  const _KeyboardAwareComposerBackdrop();

  static const double _topTrim = 8;

  @override
  Widget build(BuildContext context) {
    final chatController = ChatController.find;

    return Obx(() {
      final reservedPanelHeight = chatController.isComposerPanelReserved
          ? chatController.composerPickerHeight
          : 0.0;
      final contentTopInset = chatController.replyingTo.value == null
          ? 4.0
          : 0.0;
      final topInset = contentTopInset + _topTrim;

      return KeyboardInsetBuilder(
        child: const AdaptiveChatComposerBackdrop(),
        builder: (context, keyboardHeight, child) {
          final panelHeight = math.max(keyboardHeight, reservedPanelHeight);

          return Padding(
            padding: EdgeInsets.only(top: topInset, bottom: panelHeight),
            child: child,
          );
        },
      );
    });
  }
}

class _KeyboardAwareComposerPadding extends StatelessWidget {
  const _KeyboardAwareComposerPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KeyboardInsetBuilder(
      // The input and the round buttons share one blur pass.
      child: RepaintBoundary(child: ChatBackdropGroup(child: child)),
      builder: (context, keyboardHeight, child) {
        final bottom = MessageCompose.bottomSpacing(context, keyboardHeight);

        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: child,
        );
      },
    );
  }
}

class _RecordingIntoBinClipper extends CustomClipper<Path> {
  const _RecordingIntoBinClipper({
    required this.left,
    required this.widthFactor,
    required this.leftRadius,
    required this.rightRadius,
  });

  final double left;
  final double widthFactor;
  final double leftRadius;
  final double rightRadius;

  @override
  Path getClip(Size size) {
    final availableWidth = (size.width - left).clamp(0.0, double.infinity);
    final right = left + (availableWidth * widthFactor);
    final clippedWidth = (right - left).clamp(0.0, double.infinity);
    final effectiveLeftRadius = leftRadius.clamp(0.0, clippedWidth);
    final effectiveRightRadius = rightRadius.clamp(0.0, clippedWidth);

    final bodyBounds = Rect.fromLTRB(left, 0, right, size.height);
    final path = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          bodyBounds,
          topLeft: Radius.circular(effectiveLeftRadius),
          bottomLeft: Radius.circular(effectiveLeftRadius),
          topRight: Radius.circular(effectiveRightRadius),
          bottomRight: Radius.circular(effectiveRightRadius),
        ),
      );

    final overflowLeft = left + effectiveLeftRadius;
    final overflowRight = right - effectiveRightRadius;
    if (overflowRight > overflowLeft) {
      path.addRect(
        Rect.fromLTRB(overflowLeft, -200, overflowRight, size.height + 200),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(covariant _RecordingIntoBinClipper oldClipper) {
    return oldClipper.left != left ||
        oldClipper.widthFactor != widthFactor ||
        oldClipper.leftRadius != leftRadius ||
        oldClipper.rightRadius != rightRadius;
  }
}

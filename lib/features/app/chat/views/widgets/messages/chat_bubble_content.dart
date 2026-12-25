import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_message_attachment_groups.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/message_meta_data.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_media_bubble.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_document_bubble.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_location_bubble.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/reaction_summary.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/reply_compose.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/sticker_bubble.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/voice_message_bubble.dart';
import 'package:travel_project/features/auth/auth.dart';
import 'package:travel_project/core/utils/responsive_utils.dart';

import 'chat_message_text.dart';

class ChatBubbleContent extends StatelessWidget {
  // Bubble insets. Captions and media footers have their own spacing.
  static const _textPadding = EdgeInsets.fromLTRB(10, 5.5, 10, 9);
  static const _textFooterPadding = EdgeInsets.fromLTRB(8, 0, 8, 8);
  static const _filePadding = EdgeInsets.fromLTRB(8, 8, 4, 8);
  static const _voicePadding = EdgeInsets.fromLTRB(4, 5, 6, 8);
  static const _captionPadding = EdgeInsets.fromLTRB(8, 6, 8, 0);
  static const _mediaFooterPadding = EdgeInsets.fromLTRB(6, 0, 6, 6);

  const ChatBubbleContent({
    super.key,
    required this.data,
    required this.isMine,
    required this.currentUserId,
    required this.showTail,
    required this.showMetadata,
    this.isSelecting = false,
    this.selectedAttachmentIds = const {},
    this.onToggleAttachmentSelection,
    this.hideReactions = false,
    this.concealReactions = false,
    this.animateReactionRemoval = false,
    this.reactionAnimation,
    this.messageBodyKey,
    this.onReplyPreviewTap,
  });

  final ChatMessage data;
  final bool isMine;
  final String currentUserId;
  final bool showTail;
  final bool showMetadata;
  final bool isSelecting;
  final Set<String> selectedAttachmentIds;
  final void Function(ChatMessage, MessageAttachment)?
  onToggleAttachmentSelection;
  final bool hideReactions;
  final bool concealReactions;
  final bool animateReactionRemoval;
  final Animation<double>? reactionAnimation;
  final Key? messageBodyKey;
  final ValueChanged<String>? onReplyPreviewTap;

  @override
  Widget build(BuildContext context) {
    final hasText = data.content?.trim().isNotEmpty ?? false;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.75;
    final hasVisibleReactions = data.reactions.isNotEmpty && !hideReactions;

    Widget buildReactionSummary() => ReactionSummary(
      heartAnimation: concealReactions && !animateReactionRemoval
          ? reactionAnimation
          : null,
      currentUserId: currentUserId,
      reactions: data.reactions,
      isMine: isMine,
      reactionCapsuleInnerWidth: reactionCapsuleInnerWidth,
      inline: true,
    );

    Widget animateBubbleSize({required Widget child}) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return child;
      }
      return AnimatedSize(
        duration: const Duration(milliseconds: 280),
        reverseDuration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        // Keep the start of the text inside the clip while resizing.
        alignment: Alignment.topLeft,
        clipBehavior: Clip.hardEdge,
        child: child,
      );
    }

    Widget reactionVisibility(Widget child) {
      if (!concealReactions) return child;

      final animation = reactionAnimation;
      if (!animateReactionRemoval || animation == null) {
        return child;
      }

      return AnimatedBuilder(
        key: const ValueKey('quick-reaction-removal-animation'),
        animation: animation,
        child: child,
        builder: (context, child) {
          final progress = Curves.easeInOutCubic.transform(animation.value);
          if (!data.hasSticker) {
            return Opacity(opacity: 1 - progress, child: child);
          }
          return Align(
            alignment: Alignment.topLeft,
            widthFactor: 1,
            heightFactor: 1 - progress,
            child: Transform.scale(
              alignment: Alignment.topLeft,
              scaleX: 1,
              scaleY: 1 - progress,
              child: Opacity(opacity: 1 - progress, child: child),
            ),
          );
        },
      );
    }

    final attachmentGroups = ChatMessageAttachmentGroups.from(data.attachments);
    final voiceAttachment = attachmentGroups.voice;
    final stickerAttachment = attachmentGroups.sticker;
    final location = data.location;
    final mediaAttachments = attachmentGroups.media;
    final fileAttachments = attachmentGroups.files;
    final showStickerFooter =
        stickerAttachment != null && hasVisibleReactions && showMetadata;

    final isDark = Theme.brightnessOf(context) == .dark;

    // final bubbleBackgroundColor = isMine
    //     ? Theme.of(context).primaryColor
    //     : AppColors.whiteF2;

    final bubbleBackgroundColor = isMine
        ? Theme.of(context).primaryColor
        : isDark
        ? Color(0xFF303047)
        : AppColors.whiteF2;

    final bubbleTextColor = isMine
        ? AppColors.whiteF2
        : Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.black;

    final disableColor =
        Theme.of(context).textTheme.displayMedium?.color ?? AppColors.black;

    final isDeleted = data.deletedAt != null;

    final isEdited = data.editedAt != null;

    final messageDate =
        (isDeleted
            ? data.deletedAt
            : isEdited
            ? data.editedAt
            : data.createdAt) ??
        DateTime.now();

    final bubbleBorderRadius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(!isMine && showTail ? 4 : 18),
      bottomRight: Radius.circular(isMine && showTail ? 4 : 18),
    );

    Widget metadata({bool onMedia = false, bool visible = false}) {
      final hideMetadata = !visible && stickerAttachment == null;
      return ExcludeSemantics(
        excluding: hideMetadata,
        child: Opacity(
          opacity: hideMetadata ? 0 : 1,
          child: MessageMetadata(
            time: messageDate,
            isMine: isMine,
            isEdited: isEdited,
            sendingStatus: data.sendingStatus,
            color: onMedia
                ? AppColors.white
                : (isDeleted ? disableColor : bubbleTextColor).withValues(
                    alpha: 0.65,
                  ),
          ),
        ),
      );
    }

    Widget addMetadataHeight(
      Widget content, {
      double horizontal = 0,
      double bottom = 0,
      double metadataHeight = 16,
    }) {
      if (!showMetadata || isDeleted || hasVisibleReactions) return content;

      return Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: metadataHeight + bottom),
            child: content,
          ),
          Positioned(
            left: 0,
            right: horizontal,
            bottom: bottom,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(fit: BoxFit.scaleDown, child: metadata()),
            ),
          ),
        ],
      );
    }

    Widget overlayMetadata(Widget content) {
      if (!showMetadata || isDeleted || hasVisibleReactions) return content;

      return Stack(
        children: [
          content,
          Positioned(
            right: 8,
            bottom: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: metadata(onMedia: true),
              ),
            ),
          ),
        ],
      );
    }

    Widget withReactions(
      Widget content, {
      EdgeInsets padding = EdgeInsets.zero,
    }) {
      final animatedContent = animateBubbleSize(
        child: !hasVisibleReactions
            ? content
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  content,
                  Padding(
                    padding: padding.add(const EdgeInsets.only(top: 4)),
                    child: Row(
                      mainAxisSize: .min,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: .end,
                      children: [
                        reactionVisibility(buildReactionSummary()),
                        if (showMetadata) ...[
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: metadata(),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      );
      if (!showMetadata || isDeleted || stickerAttachment != null) {
        return animatedContent;
      }

      return Stack(
        children: [
          animatedContent,
          Positioned(
            left: padding.left,
            right: padding.right,
            bottom: padding.bottom,
            child: Align(
              alignment: Alignment.bottomRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: metadata(visible: true),
              ),
            ),
          ),
        ],
      );
    }

    final useCaptionMetadata =
        showMetadata &&
        !hasVisibleReactions &&
        hasText &&
        data.linkPreview == null;

    Widget mediaContent() {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChatMediaBubble(
            message: data,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            bubbleBackgroundColor: bubbleBackgroundColor,
            isSelecting: isSelecting && mediaAttachments.length > 1,
            selectedAttachmentIds: selectedAttachmentIds,
            onToggleSelection: onToggleAttachmentSelection == null
                ? null
                : (attachment) =>
                      onToggleAttachmentSelection!(data, attachment),
          ),
          if (hasText || data.linkPreview != null)
            Padding(
              padding: _captionPadding.copyWith(
                bottom: useCaptionMetadata ? 8 : 0,
              ),
              child: ChatMessageTextContent(
                data: data,
                textColor: bubbleTextColor,
                isMine: isMine,
                inlineMetadataBuilder: useCaptionMetadata
                    ? (_) => metadata()
                    : null,
              ),
            ),
        ],
      );
    }

    Widget buildMessageBubble() {
      if (isDeleted) {
        return Container(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          padding: const .fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor.withValues(alpha: 0.2),
            border: Border.all(color: disableColor.withValues(alpha: 0.2)),
            borderRadius: bubbleBorderRadius,
          ),
          child: addMetadataHeight(
            Text(
              LocaleKeys.thisMessageWasDeleted.tr,
              style: TextStyle(
                fontSize: getResponsive(13),
                height: 1.3,
                color: disableColor.withValues(alpha: 0.6),
              ),
            ),
          ),
        );
      }
      if (stickerAttachment != null) {
        return showStickerFooter
            ? StickerBubble(attachment: stickerAttachment)
            : withReactions(
                overlayMetadata(StickerBubble(attachment: stickerAttachment)),
              );
      }
      if (location != null) {
        return Stack(
          children: [
            ChatLocationBubble(
              location: location,
              borderRadius: bubbleBorderRadius,
            ),
            if (hasVisibleReactions || showMetadata)
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (hasVisibleReactions)
                        reactionVisibility(
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: buildReactionSummary(),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      if (showMetadata)
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: metadata(onMedia: true, visible: true),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }
      if (mediaAttachments.isNotEmpty) {
        return Container(
          width: 280,
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: bubbleBackgroundColor,
            borderRadius: bubbleBorderRadius,
          ),
          child: withReactions(
            useCaptionMetadata
                ? mediaContent()
                : addMetadataHeight(
                    mediaContent(),
                    horizontal: 10,
                    bottom: 6,
                    metadataHeight:
                        (data.content?.trim().isEmpty ?? true) &&
                            data.linkPreview == null
                        ? 20
                        : 16,
                  ),
            padding: _mediaFooterPadding,
          ),
        );
      }
      return Container(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        padding: voiceAttachment != null
            ? _voicePadding
            : fileAttachments.isNotEmpty
            ? _filePadding
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: bubbleBackgroundColor,
          borderRadius: bubbleBorderRadius,
        ),
        child: withReactions(
          voiceAttachment != null
              ? addMetadataHeight(
                  VoiceMessageBubble(
                    message: data,
                    attachment: voiceAttachment,
                    isMine: isMine,
                  ),
                  metadataHeight: 0,
                )
              : fileAttachments.isNotEmpty
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ChatDocumentBubble(
                      message: data,
                      attachments: fileAttachments,
                      isMine: isMine,
                      metadata:
                          !hasText &&
                              data.linkPreview == null &&
                              showMetadata &&
                              !hasVisibleReactions
                          ? metadata()
                          : null,
                    ),
                    if (hasText || data.linkPreview != null) ...[
                      const Gap(5),
                      if (data.linkPreview != null)
                        addMetadataHeight(
                          ChatMessageTextContent(
                            data: data,
                            textColor: bubbleTextColor,
                            isMine: isMine,
                          ),
                        )
                      else
                        ChatMessageTextContent(
                          data: data,
                          textColor: bubbleTextColor,
                          isMine: isMine,
                          inlineMetadataBuilder:
                              showMetadata && !hasVisibleReactions
                              ? (_) => metadata()
                              : null,
                        ),
                    ],
                  ],
                )
              : Padding(
                  padding: hasVisibleReactions
                      ? const EdgeInsets.fromLTRB(9, 4.5, 9, 0)
                      : _textPadding,
                  child: data.linkPreview != null || !hasText
                      ? addMetadataHeight(
                          ChatMessageTextContent(
                            data: data,
                            textColor: bubbleTextColor,
                            isMine: isMine,
                          ),
                        )
                      : ChatMessageTextContent(
                          data: data,
                          textColor: bubbleTextColor,
                          isMine: isMine,
                          metadataLineGap: ResponsiveUtils.scale(6),
                          metadataInFooter: hasVisibleReactions,
                          inlineMetadataBuilder: showMetadata
                              ? (_) => metadata()
                              : null,
                        ),
                ),

          padding: voiceAttachment == null && fileAttachments.isEmpty
              ? _textFooterPadding
              : EdgeInsets.zero,
        ),
      );
    }

    final messageBubble = buildMessageBubble();

    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: isMine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: .only(left: isMine ? 56 : 8, right: isMine ? 8 : 56),
                child: Column(
                  key: messageBodyKey,
                  mainAxisSize: .min,
                  crossAxisAlignment: isMine ? .end : .start,
                  children: [
                    if (data.replyTo == null)
                      messageBubble
                    else
                      ReplyComposition(
                        currentUserId: currentUserId,
                        reply: data.replyTo!,
                        replierName: isMine
                            ? LocaleKeys.you.tr
                            : data.sender?.name ?? LocaleKeys.user.tr,
                        isMine: isMine,
                        messageBubble: messageBubble,
                        onTap: onReplyPreviewTap == null
                            ? null
                            : () => onReplyPreviewTap!(data.replyTo!.id),
                      ),
                    if (showStickerFooter)
                      Transform.translate(
                        offset: const Offset(0, -6),
                        child: SizedBox(
                          width: 176,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              reactionVisibility(
                                Container(
                                  margin: const .only(left: 24),
                                  child: buildReactionSummary(),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: MessageMetadata(
                                      time: messageDate,
                                      isMine: isMine,
                                      isEdited: isEdited,
                                      sendingStatus: data.sendingStatus,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

double reactionCapsuleInnerWidth(List<MessageReaction> reactions) {
  final uniqueEmojiCount = reactions.map((reaction) => reaction.emoji).toSet();
  final visibleEmojiCount = uniqueEmojiCount.length > 3
      ? 3
      : uniqueEmojiCount.length;
  final visibleProfileCount = reactions
      .map((reaction) => reaction.userId)
      .toSet()
      .length
      .clamp(0, 3);
  final profileWidth = visibleProfileCount == 0
      ? 0.0
      : 18 + ((visibleProfileCount - 1) * 13) + 4;
  return 14.0 + (visibleEmojiCount * 19) + profileWidth;
}

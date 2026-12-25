import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';

/// Classifies a message's attachments once for bubble rendering.
class ChatMessageAttachmentGroups {
  ChatMessageAttachmentGroups._({
    required this.voice,
    required this.sticker,
    required this.media,
    required this.files,
  });

  factory ChatMessageAttachmentGroups.from(
    List<MessageAttachment> attachments,
  ) {
    MessageAttachment? voice;
    MessageAttachment? sticker;
    final media = <MessageAttachment>[];
    final files = <MessageAttachment>[];

    for (final attachment in attachments) {
      if (voice == null && attachment.kind == AttachmentKind.VOICE) {
        voice = attachment;
      }
      if (sticker == null && attachment.isSticker) sticker = attachment;
      if (attachment.isMedia && attachment.hasContent) media.add(attachment);
      if (attachment.kind == AttachmentKind.FILE) files.add(attachment);
    }

    return ChatMessageAttachmentGroups._(
      voice: voice,
      sticker: sticker,
      media: List.unmodifiable(media),
      files: List.unmodifiable(files),
    );
  }

  final MessageAttachment? voice;
  final MessageAttachment? sticker;
  final List<MessageAttachment> media;
  final List<MessageAttachment> files;
}

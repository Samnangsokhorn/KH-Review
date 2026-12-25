import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_message_attachment_groups.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';

void main() {
  test('classifies message attachments in one pass', () {
    const voice = MessageAttachment(
      id: 'voice',
      kind: AttachmentKind.VOICE,
      originalName: 'voice.m4a',
      waveform: [],
    );
    const sticker = MessageAttachment(
      id: 'sticker',
      kind: AttachmentKind.STICKER,
      originalName: 'sticker.webp',
      mimeType: 'image/webp',
      contentUrl: '/sticker.webp',
      waveform: [],
    );
    const media = MessageAttachment(
      id: 'media',
      kind: AttachmentKind.IMAGE,
      originalName: 'photo.jpg',
      contentUrl: '/photo.jpg',
      waveform: [],
    );
    const file = MessageAttachment(
      id: 'file',
      kind: AttachmentKind.FILE,
      originalName: 'document.pdf',
      contentUrl: '/document.pdf',
      waveform: [],
    );

    final groups = ChatMessageAttachmentGroups.from(const [
      voice,
      sticker,
      media,
      file,
    ]);

    expect(groups.voice, voice);
    expect(groups.sticker, sticker);
    expect(groups.media, [media]);
    expect(groups.files, [file]);
  });
}

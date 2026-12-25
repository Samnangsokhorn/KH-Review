import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/services/chat_attachment_download_manager.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';

void main() {
  const image = MessageAttachment(
    id: 'image',
    kind: AttachmentKind.IMAGE,
    originalName: 'photo.jpg',
    waveform: [],
    contentUrl: 'https://example.com/photo.jpg',
  );
  const video = MessageAttachment(
    id: 'video',
    kind: AttachmentKind.VIDEO,
    originalName: 'clip.mp4',
    waveform: [],
    contentUrl: 'https://example.com/clip.mp4',
  );
  const file = MessageAttachment(
    id: 'file',
    kind: AttachmentKind.FILE,
    originalName: 'document.pdf',
    waveform: [],
    contentUrl: 'https://example.com/document.pdf',
  );

  test('mobile chat images and videos save directly to the gallery', () {
    expect(
      ChatAttachmentDownloadManager.destinationFor(
        attachment: image,
        isMobile: true,
      ),
      ChatSaveDestination.gallery,
    );
    expect(
      ChatAttachmentDownloadManager.destinationFor(
        attachment: video,
        isMobile: true,
      ),
      ChatSaveDestination.gallery,
    );
  });

  test('mobile chat files use the location picker', () {
    expect(
      ChatAttachmentDownloadManager.destinationFor(
        attachment: file,
        isMobile: true,
      ),
      ChatSaveDestination.locationPicker,
    );
  });

  test('desktop chat attachments use the location picker', () {
    for (final attachment in [image, video, file]) {
      expect(
        ChatAttachmentDownloadManager.destinationFor(
          attachment: attachment,
          isMobile: false,
        ),
        ChatSaveDestination.locationPicker,
      );
    }
  });
}

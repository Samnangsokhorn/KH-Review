import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/services/chat_attachment_download_manager.dart';
import 'package:travel_project/features/app/chat/view_models/repo/chat_repository.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(MockChatData.initialize);

  test('parses and serializes link preview metadata', () {
    final message = ChatMessage.fromJson({
      'id': 'message-1',
      'clientMessageId': 'client-message-1',
      'conversationId': 'conversation-1',
      'senderId': 'user-1',
      'content': 'https://t.me/telegram',
      'createdAt': '2026-08-21T06:01:30.000Z',
      'sendingStatus': 'delivered',
      'attachments': <dynamic>[],
      'reactions': <dynamic>[],
      'linkPreview': {
        'url': 'https://t.me/telegram',
        'siteName': 'Telegram',
        'title': 'Telegram News',
        'description': 'Official Telegram updates.',
        'imageUrl': 'https://telegram.org/img/t_logo.png',
      },
    });

    expect(message.hasLinkPreview, isTrue);
    expect(message.linkPreview?.siteName, 'Telegram');
    expect(message.linkPreview?.url, 'https://t.me/telegram');
    expect(
      (message.toJson()['linkPreview'] as Map<String, dynamic>)['title'],
      'Telegram News',
    );
  });

  test('keeps link preview optional for existing messages', () {
    final message = ChatMessage.fromJson({
      'id': 'message-2',
      'clientMessageId': 'client-message-2',
      'conversationId': 'conversation-1',
      'senderId': 'user-1',
      'createdAt': '2026-08-21T06:02:30.000Z',
      'sendingStatus': 'delivered',
      'attachments': <dynamic>[],
      'reactions': <dynamic>[],
    });

    expect(message.hasLinkPreview, isFalse);
    expect(message.isAutomatic, isFalse);
    expect(message.toJson()['linkPreview'], isNull);
  });

  test('parses and serializes a shared location', () {
    final message = ChatMessage.fromJson({
      'id': 'location-1',
      'clientMessageId': 'location-client-1',
      'conversationId': 'conversation-1',
      'senderId': 'user-1',
      'createdAt': '2026-08-25T06:02:30.000Z',
      'sendingStatus': 'delivered',
      'attachments': <dynamic>[],
      'reactions': <dynamic>[],
      'location': {
        'latitude': 11.5564,
        'longitude': 104.9282,
        'title': 'Wat Phnom',
        'address': 'Phnom Penh, Cambodia',
        'googlePlaceId': 'wat-phnom-place-id',
      },
    });

    expect(message.hasLocation, isTrue);
    expect(message.location?.title, 'Wat Phnom');
    expect(message.location?.latitude, 11.5564);

    final encoded = message.toJson()['location'] as Map<String, dynamic>;
    expect(encoded['longitude'], 104.9282);
    expect(encoded['googlePlaceId'], 'wat-phnom-place-id');
  });

  test('parses and serializes automatic business messages', () {
    final message = ChatMessage.fromJson({
      'id': 'automatic-1',
      'clientMessageId': 'automatic-client-1',
      'conversationId': 'conversation-1',
      'senderId': 'business-1',
      'content': 'Welcome! How can we help?',
      'createdAt': '2026-08-24T11:23:00.000Z',
      'sendingStatus': 'delivered',
      'isAutomatic': true,
      'attachments': <dynamic>[],
      'reactions': <dynamic>[],
    });

    expect(message.isAutomatic, isTrue);
    expect(message.toJson()['isAutomatic'], isTrue);
    expect(message.copyWith().isAutomatic, isTrue);
  });

  test('classifies image, GIF, video, and sticker attachments', () {
    const gif = MessageAttachment(
      id: 'gif-1',
      kind: AttachmentKind.IMAGE,
      originalName: 'reaction.gif',
      mimeType: 'image/gif',
      waveform: [],
      contentUrl: 'https://example.com/reaction.gif',
    );
    const video = MessageAttachment(
      id: 'video-1',
      kind: AttachmentKind.VIDEO,
      originalName: 'clip.mp4',
      waveform: [],
      contentUrl: '/tmp/clip.mp4',
    );
    const sticker = MessageAttachment(
      id: 'sticker-1',
      kind: AttachmentKind.STICKER,
      originalName: '👋',
      waveform: [],
    );

    expect(gif.isMedia, isTrue);
    expect(gif.isGif, isTrue);
    expect(gif.previewLabel, 'GIF');
    expect(gif.isNetworkContent, isTrue);
    expect(video.isVideo, isTrue);
    expect(video.isNetworkContent, isFalse);
    expect(video.previewLabel, 'Video');
    expect(sticker.isSticker, isTrue);
    expect(sticker.previewLabel, 'Sticker');
  });

  test('parses attachment kinds without depending on API letter casing', () {
    expect(AttachmentKind.fromJson('voice'), AttachmentKind.VOICE);
    expect(AttachmentKind.fromJson(' Video '), AttachmentKind.VIDEO);
    expect(AttachmentKind.fromJson('IMAGE'), AttachmentKind.IMAGE);
  });

  test('formats document metadata for message bubbles', () {
    const document = MessageAttachment(
      id: 'file-1',
      kind: AttachmentKind.FILE,
      originalName: 'trip-plan.pdf',
      mimeType: 'application/pdf',
      size: 1572864,
      waveform: [],
      contentUrl: '/tmp/trip-plan.pdf',
    );

    expect(document.fileExtension, 'PDF');
    expect(document.formattedSize, '1.5 MB');
    expect(document.previewLabel, 'trip-plan.pdf');
  });

  test('replaces unavailable legacy mock media with working hosts', () async {
    final page = await ChatRepository().fetchMessagePage(
      conversationId: 'conversation-media-test',
      userId: 'current-user-id',
      limit: 100,
    );
    final media = page.messages
        .expand((message) => message.attachments)
        .where((attachment) => attachment.isMedia)
        .toList();

    expect(media, isNotEmpty);
    expect(
      media.any(
        (attachment) => attachment.contentUrl!.startsWith(
          'https://commondatastorage.googleapis.com/',
        ),
      ),
      isFalse,
    );
    expect(
      media
          .where((attachment) => attachment.isVideo)
          .every(
            (attachment) =>
                attachment.contentUrl!.contains('flutter.github.io') ||
                attachment.contentUrl!.contains('interactive-examples.mdn'),
          ),
      isTrue,
    );
    expect(
      media
          .where((attachment) => attachment.isVideo)
          .every((attachment) => attachment.thumbnailUrl != null),
      isTrue,
    );
  });

  test('maps mock message senders from conversation JSON members', () async {
    final page = await ChatRepository().fetchMessagePage(
      conversationId: MockChatData.mekongHotelConversationId,
      userId: MockChatData.currentUserId,
      limit: 100,
    );

    final sendersById = {
      for (final message in page.messages)
        if (message.sender != null) message.senderId: message.sender!,
    };

    expect(sendersById[MockChatData.currentUserId]?.name, 'You');
    expect(sendersById[MockChatData.hotelUserId]?.name, 'G Mekong Hotel');
    expect(
      sendersById[MockChatData.hotelUserId]?.avatarUrl,
      MockChatData.hotelImageUrl,
    );
  });

  test('resolves local attachments without downloading them again', () async {
    final directory = await Directory.systemTemp.createTemp(
      'chat-download-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/guide.pdf');
    await source.writeAsBytes(const [1, 2, 3, 4]);
    final attachment = MessageAttachment(
      id: 'local-guide',
      kind: AttachmentKind.FILE,
      originalName: 'guide.pdf',
      size: 4,
      waveform: const [],
      contentUrl: source.path,
    );

    final manager = ChatAttachmentDownloadManager.instance;
    final resolved = await manager.download(attachment);
    final entry = manager.entryFor(attachment);

    expect(resolved.path, source.path);
    expect(entry.status, ChatDownloadStatus.cached);
    expect(entry.progress, isNull);
  });
}

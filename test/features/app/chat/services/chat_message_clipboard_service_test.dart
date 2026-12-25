import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/chat_local_media.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/services/chat_message_clipboard_service.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('paste downloads an internet image exposed as clipboard HTML', () async {
    const clipboardChannel = MethodChannel('net.cubiclab.clipboard/methods');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(clipboardChannel, (call) async {
          if (call.method != 'pasteRichText') return null;
          return {
            'text': 'https://cdn.example.com/photo',
            'html': '<img src="https://cdn.example.com/photo">',
            'imageBytes': null,
          };
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, null),
    );
    Uri? downloadedUri;
    String? expectedMimeType;

    final payload = await ChatMessageClipboardService.readPastePayload(
      remoteMediaLoader: (uri, mimeType) async {
        downloadedUri = uri;
        expectedMimeType = mimeType;
        return const ChatLocalMedia(
          path: '/tmp/photo.png',
          name: 'photo.png',
          mimeType: 'image/png',
        );
      },
    );

    expect(downloadedUri, Uri.parse('https://cdn.example.com/photo'));
    expect(expectedMimeType, 'image/*');
    expect(payload.media.single.name, 'photo.png');
    expect(payload.text, isNull);
  });

  test('paste downloads a direct internet video URL', () async {
    const clipboardChannel = MethodChannel('net.cubiclab.clipboard/methods');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(clipboardChannel, (call) async {
          if (call.method != 'pasteRichText') return null;
          return {
            'text': 'https://cdn.example.com/movie.mp4?token=abc',
            'html': null,
            'imageBytes': null,
          };
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, null),
    );
    Uri? downloadedUri;

    final payload = await ChatMessageClipboardService.readPastePayload(
      remoteMediaLoader: (uri, mimeType) async {
        downloadedUri = uri;
        expect(mimeType, 'video/mp4');
        return const ChatLocalMedia(
          path: '/tmp/movie.mp4',
          name: 'movie.mp4',
          mimeType: 'video/mp4',
        );
      },
    );

    expect(
      downloadedUri,
      Uri.parse('https://cdn.example.com/movie.mp4?token=abc'),
    );
    expect(payload.media.single.name, 'movie.mp4');
    expect(payload.text, isNull);
  });

  test(
    'bulk text copy writes all messages in one clipboard operation',
    () async {
      final writes = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              writes.add((call.arguments as Map)['text'] as String);
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await ChatMessageClipboardService.copyMessages([
        _message('1', 'First message'),
        _message('2', 'Second message'),
      ]);
      expect(writes, ['First message\n\nSecond message']);
      await ChatMessageClipboardService.copyMessages([]);
      expect(writes.length, 1);
    },
  );

  test('video message copied in the app can be pasted as video', () async {
    final directory = await Directory.systemTemp.createTemp(
      'chat-video-clipboard-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final video = File('${directory.path}/message-video.mp4');
    await video.writeAsBytes(const [0, 0, 0, 0, 0x66, 0x74, 0x79, 0x70]);

    const clipboardChannel = MethodChannel('net.cubiclab.clipboard/methods');
    Map<dynamic, dynamic>? copiedData;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(clipboardChannel, (call) async {
          if (call.method == 'copyRichText') {
            copiedData = call.arguments as Map<dynamic, dynamic>;
            return true;
          }
          if (call.method == 'pasteRichText') {
            return {
              'text': copiedData?['text'],
              'html': copiedData?['html'],
              'imageBytes': null,
            };
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(clipboardChannel, null),
    );

    final copiedCount = await ChatMessageClipboardService.copyMessages([
      _messageWithVideo(video.path),
    ], canWriteFiles: false);
    final payload = await ChatMessageClipboardService.readPastePayload();

    expect(copiedCount, 1);
    expect(copiedData?['text'], video.path);
    expect(copiedData?['html'], contains('data-khreview-clipboard'));
    expect(payload.text, isNull);
    expect(payload.media, hasLength(1));
    expect(payload.media.single.path, video.path);
    expect(payload.media.single.name, 'message-video.mp4');
    expect(payload.media.single.mimeType, 'video/mp4');
  });
}

ChatMessage _message(String id, String content) => ChatMessage(
  id: id,
  clientMessageId: id,
  conversationId: 'conversation-1',
  senderId: 'me',
  content: content,
  createdAt: DateTime(2026),
  attachments: const [],
  reactions: const [],
  sendingStatus: SendingStatus.delivered,
);

ChatMessage _messageWithVideo(String path) => ChatMessage(
  id: 'video-message',
  clientMessageId: 'video-message',
  conversationId: 'conversation-1',
  senderId: 'me',
  createdAt: DateTime(2026),
  attachments: [
    MessageAttachment(
      id: 'video',
      kind: AttachmentKind.VIDEO,
      originalName: 'message-video.mp4',
      waveform: const [],
      mimeType: 'video/mp4',
      contentUrl: path,
    ),
  ],
  reactions: const [],
  sendingStatus: SendingStatus.delivered,
);

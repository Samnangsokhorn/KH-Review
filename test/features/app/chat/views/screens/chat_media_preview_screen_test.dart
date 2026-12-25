import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/message_sender.dart';
import 'package:travel_project/features/app/chat/views/screens/chat_media_preview_screen.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

void main() {
  testWidgets('preview shows Telegram-style message context and page count', (
    tester,
  ) async {
    final createdAt = DateTime(2026, 8, 24, 10, 30);
    final attachments = [
      MessageAttachment(
        id: 'image-1',
        kind: AttachmentKind.IMAGE,
        originalName: 'river.jpg',
        mimeType: 'image/jpeg',
        waveform: const [],
        createdAt: createdAt,
        contentUrl: '/missing/river.jpg',
      ),
      MessageAttachment(
        id: 'image-2',
        kind: AttachmentKind.IMAGE,
        originalName: 'market.jpg',
        mimeType: 'image/jpeg',
        waveform: const [],
        createdAt: createdAt,
        contentUrl: '/missing/market.jpg',
      ),
    ];
    final message = ChatMessage(
      id: 'message-1',
      clientMessageId: 'client-1',
      conversationId: 'conversation-1',
      senderId: 'user-2',
      content: 'Photos from the riverside',
      createdAt: createdAt,
      attachments: attachments,
      reactions: const [],
      sendingStatus: SendingStatus.delivered,
      sender: const MessageSender(
        id: 'user-2',
        username: 'dara',
        displayName: 'Dara',
        avatarUrl: null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChatMediaPreviewScreen(
          message: message,
          attachments: attachments,
          initialIndex: 0,
        ),
      ),
    );
    // A preview can legitimately keep an indeterminate download indicator
    // running, so wait only for the initial async file check and UI frame.
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Dara'), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('Photos from the riverside'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('2 of 2'), findsOneWidget);
  });

  testWidgets('three-dot button opens the media action menu', (tester) async {
    final createdAt = DateTime(2026, 8, 24, 10, 30);
    final attachment = MessageAttachment(
      id: 'image-menu',
      kind: AttachmentKind.IMAGE,
      originalName: 'river.jpg',
      mimeType: 'image/jpeg',
      waveform: const [],
      createdAt: createdAt,
      contentUrl: '/missing/river.jpg',
    );
    final message = ChatMessage(
      id: 'message-menu',
      clientMessageId: 'client-menu',
      conversationId: 'conversation-1',
      senderId: 'user-2',
      createdAt: createdAt,
      attachments: [attachment],
      reactions: const [],
      sendingStatus: SendingStatus.delivered,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChatMediaPreviewScreen(
          message: message,
          attachments: [attachment],
          initialIndex: 0,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byTooltip('More media actions'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Save image'), findsOneWidget);
  });
}

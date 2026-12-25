import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_media_bubble.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

void main() {
  testWidgets('album selection toggles individual media tiles', (tester) async {
    const first = MessageAttachment(
      id: 'photo-1',
      kind: AttachmentKind.IMAGE,
      originalName: 'first.jpg',
      contentUrl: '/missing/first.jpg',
      width: 1200,
      height: 1200,
      waveform: [],
    );
    const second = MessageAttachment(
      id: 'photo-2',
      kind: AttachmentKind.IMAGE,
      originalName: 'second.jpg',
      contentUrl: '/missing/second.jpg',
      waveform: [],
    );
    final toggled = <String>[];
    final message = ChatMessage(
      id: 'album',
      clientMessageId: 'album',
      conversationId: 'conversation',
      senderId: 'sender',
      createdAt: DateTime(2026),
      attachments: const [first, second],
      reactions: const [],
      sendingStatus: SendingStatus.delivered,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatMediaBubble(
            message: message,
            bubbleBackgroundColor: Colors.blue,
            isSelecting: true,
            selectedAttachmentIds: const {'photo-1'},
            onToggleSelection: (attachment) => toggled.add(attachment.id),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);

    final firstImage = tester.widget<Image>(find.byType(Image).first);
    final decoded = firstImage.image as ResizeImage;
    final tileSize = tester.getSize(find.byType(Image).first);
    final pixelRatio = MediaQuery.devicePixelRatioOf(
      tester.element(find.byType(Image).first),
    );
    // A square source must cover the taller dimension without decoding the
    // previous fixed 900-pixel image for this small album tile.
    expect(decoded.width, (tileSize.longestSide * pixelRatio).ceil());
    expect(decoded.width, lessThan(900));

    await tester.tap(find.byKey(const ValueKey('media-selection-photo-2')));

    expect(toggled, ['photo-2']);
  });
}

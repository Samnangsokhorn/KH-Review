import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_sender.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_pinned_messages_sheet.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

void main() {
  testWidgets('shows every pinned message with navigation controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showChatPinnedMessagesSheet(context, messages: _messages),
              child: const Text('Open pins'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open pins'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('pinned-messages-sheet')), findsOneWidget);
    expect(find.text('2 Pinned Messages'), findsOneWidget);
    expect(find.text('Older pinned message'), findsOneWidget);
    expect(find.text('Newest pinned message'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('navigate-to-pinned-older')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('navigate-to-pinned-newest')),
      findsOneWidget,
    );
    expect(find.text('Unpin All Messages'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('pinned-messages-blurry-header')),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.byKey(const ValueKey('unpin-all-messages'))).dx,
      closeTo(
        tester
            .getCenter(find.byKey(const ValueKey('pinned-messages-sheet')))
            .dx,
        0.01,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters pins and navigation returns the message id', (
    tester,
  ) async {
    ChatPinnedMessagesSheetResult? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showChatPinnedMessagesSheet(
                  context,
                  messages: _messages,
                );
              },
              child: const Text('Open pins'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open pins'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-pinned-messages')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('pinned-messages-search-field')),
      'older',
    );
    await tester.pump();

    expect(find.text('Older pinned message'), findsOneWidget);
    expect(find.text('Newest pinned message'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('navigate-to-pinned-older')));
    await tester.pumpAndSettle();
    expect(result?.messageId, 'older');
    expect(result?.unpinAll, isFalse);
  });

  testWidgets('unpin all returns a separate non-navigation result', (
    tester,
  ) async {
    ChatPinnedMessagesSheetResult? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showChatPinnedMessagesSheet(
                  context,
                  messages: _messages,
                );
              },
              child: const Text('Open pins'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open pins'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('unpin-all-messages')));
    await tester.pumpAndSettle();

    expect(result?.unpinAll, isTrue);
    expect(result?.messageId, isNull);
  });
}

final _messages = [
  _message('newest', 'Newest pinned message', DateTime(2026, 8, 9, 9, 45)),
  _message('older', 'Older pinned message', DateTime(2026, 7, 11, 14, 6)),
];

ChatMessage _message(String id, String content, DateTime createdAt) {
  return ChatMessage(
    id: id,
    clientMessageId: id,
    conversationId: 'conversation-1',
    senderId: 'current-user-id',
    content: content,
    createdAt: createdAt,
    attachments: const [],
    reactions: const [],
    sendingStatus: SendingStatus.delivered,
    sender: const MessageSender(
      id: 'current-user-id',
      username: 'me',
      displayName: 'You',
    ),
    isPinned: true,
  );
}

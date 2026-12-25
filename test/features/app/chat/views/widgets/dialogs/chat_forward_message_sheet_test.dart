import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_forward_message_sheet.dart';

void main() {
  testWidgets('shows Telegram-style searchable conversation list', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ChatForwardMessageSheet())),
    );

    expect(find.byKey(const ValueKey('forward-message-sheet')), findsOneWidget);
    expect(find.text('Forward'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('forward-destinations-list')),
      findsOneWidget,
    );
    expect(find.text('Saved Messages'), findsOneWidget);
    expect(find.byKey(const ValueKey('forward-folder-tabs')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('forward-destination-search')),
      'coffee',
    );
    await tester.pump();

    expect(find.text('Best Coffee & Bakery'), findsOneWidget);
    expect(find.text('Travel Buddies'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selects multiple chats and returns them from send', (
    tester,
  ) async {
    ChatForwardSelection? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showChatForwardMessageSheet(context);
              },
              child: const Text('Open forward'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open forward'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('toggle-forward-selection')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('forward-destination-conversation-1')),
    );
    await tester.tap(
      find.byKey(const ValueKey('forward-destination-best-coffee')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Send to 2 chats'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('send-forward-message')));
    await tester.pumpAndSettle();

    expect(result?.destinations.map((destination) => destination.id), [
      'conversation-1',
      'best-coffee',
    ]);
  });
}

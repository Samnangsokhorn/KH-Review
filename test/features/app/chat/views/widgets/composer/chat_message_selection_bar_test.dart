import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_page.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_message_selection_bar.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_forward_message_sheet.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';

void main() {
  setUpAll(MockChatData.initialize);

  Future<ChatController> pumpBar(WidgetTester tester) async {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final older = _message('older', DateTime(2026, 1, 1));
    final newer = _message('newer', DateTime(2026, 1, 2));
    controller.messagePage.value = MessagePage(
      messages: [newer, older],
      nextCursor: null,
      hasMore: false,
    );
    controller.startMessageSelection(newer);
    controller.toggleMessageSelection(older);
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: ChatMessageSelectionBar(controller: controller),
              );
            },
          ),
        ),
      ),
    );
    return controller;
  }

  testWidgets('Copy includes both selected messages and exits selection', (
    tester,
  ) async {
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final controller = await pumpBar(tester);
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(clipboard, 'older\n\nnewer');
    expect(controller.isSelectingMessages.value, isFalse);
  });

  testWidgets('Forward sends all selected messages in order', (tester) async {
    final controller = await pumpBar(tester);
    await tester.tap(find.text('Forward'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(chatForwardDestinations[1].name));
    await tester.pumpAndSettle();
    expect(controller.messagePage.value.messages.map((m) => m.content), [
      'newer',
      'older',
      'newer',
      'older',
    ]);
    expect(controller.isSelectingMessages.value, isFalse);
  });

  testWidgets('Delete waits for confirmation and deletes the selection', (
    tester,
  ) async {
    final controller = await pumpBar(tester);
    AppSize.init(tester.element(find.byType(ChatMessageSelectionBar)));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete 2 selected messages?'), findsOneWidget);
    expect(controller.messagePage.value.messages.length, 2);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(controller.messagePage.value.messages, isEmpty);
    expect(controller.isSelectingMessages.value, isFalse);
  });
}

ChatMessage _message(String text, DateTime date) => ChatMessage(
  id: text,
  clientMessageId: text,
  conversationId: 'conversation-1',
  senderId: 'other',
  content: text,
  createdAt: date,
  attachments: const [],
  reactions: const [],
  sendingStatus: SendingStatus.delivered,
);

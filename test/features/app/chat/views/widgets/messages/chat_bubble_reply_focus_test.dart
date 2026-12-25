import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_bubble.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  setUpAll(() => initializeDateFormatting('en_US'));
  tearDown(Get.reset);

  testWidgets('reply swipe keeps the focused composer open', (tester) async {
    Get.put(AppTranslationController());
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    bool? wasFocusedWhenReplyStarted;

    await tester.pumpWidget(
      _TestApp(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: focusNode.unfocus,
          child: Column(
            children: [
              Expanded(
                child: ChatBubble(
                  data: _message('reply', 'Swipe this message'),
                  isMine: true,
                  showTail: true,
                  deleteForEveryoneName: 'Recipient',
                  onReply: (_) {
                    wasFocusedWhenReplyStarted = focusNode.hasFocus;
                  },
                ),
              ),
              TextField(focusNode: focusNode),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    final target = find.textContaining(
      'Swipe this message',
      findRichText: true,
    );
    final gesture = await tester.startGesture(tester.getCenter(target));
    await gesture.moveBy(const Offset(-24, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-80, 0));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(wasFocusedWhenReplyStarted, isTrue);
    expect(focusNode.hasFocus, isTrue);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      translations: AppTranslation(),
      locale: AppTranslation.localeENG,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            AppSize.init(context);
            return Center(
              child: SizedBox(width: 400, height: 500, child: child),
            );
          },
        ),
      ),
    );
  }
}

ChatMessage _message(String id, String content) {
  return ChatMessage(
    id: id,
    clientMessageId: id,
    conversationId: 'conversation-1',
    senderId: 'current-user-id',
    content: content,
    createdAt: DateTime(2026),
    attachments: const [],
    reactions: const [],
    sendingStatus: SendingStatus.delivered,
  );
}

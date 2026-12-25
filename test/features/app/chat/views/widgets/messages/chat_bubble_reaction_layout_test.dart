import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_bubble_content.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en_US'));
  tearDown(Get.reset);

  testWidgets('short text stays inside the clip when reactions toggle', (
    tester,
  ) async {
    var hasReaction = false;
    late StateSetter rebuild;
    final message = _message('short', 'Hey bro');
    await tester.pumpWidget(
      _TestApp(
        child: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return Align(
              alignment: Alignment.topRight,
              child: ChatBubbleContent(
                data: message.copyWith(
                  reactions: hasReaction ? message.reactions : const [],
                ),
                isMine: true,
                currentUserId: 'current-user-id',
                showTail: true,
                showMetadata: true,
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final animation = find.byType(AnimatedSize);
    final initialWidth = tester.getSize(animation).width;
    for (final value in [true, false, true, false]) {
      rebuild(() => hasReaction = value);
      await tester.pump();
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final clip = tester.getRect(animation);
        final text = tester.getRect(find.text('Hey bro'));
        expect(text.left, greaterThanOrEqualTo(clip.left - 0.1));
        expect(text.right, lessThanOrEqualTo(clip.right + 0.1));
        expect(tester.takeException(), isNull);
      }
      expect(tester.getSize(animation).width, closeTo(initialWidth, 0.1));
    }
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
    reactions: [
      MessageReaction(
        id: 'reaction-$id',
        userId: 'current-user-id',
        emoji: '👍',
        createdAt: DateTime(2026),
      ),
    ],
    sendingStatus: SendingStatus.delivered,
  );
}

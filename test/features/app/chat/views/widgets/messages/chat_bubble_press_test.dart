import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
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

  testWidgets(
    'hold compresses, drag cancels, and menu releases with one haptic',
    (tester) async {
      Get.put(AppTranslationController());
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });
      await tester.pumpWidget(
        _TestApp(
          child: ListView(
            children: [
              ChatBubble(
                data: _message('press', 'Hold this message'),
                isMine: true,
                showTail: true,
                deleteForEveryoneName: 'Recipient',
              ),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      );
      double scale() => tester
          .widget<Transform>(
            find.byKey(const ValueKey('chat-bubble-press-scale')),
          )
          .transform
          .storage[0];
      final target = find.textContaining(
        'Hold this message',
        findRichText: true,
      );
      var gesture = await tester.startGesture(tester.getCenter(target));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(), 1);
      await gesture.up();
      await tester.pump();
      expect(scale(), 1);
      expect(haptics, isEmpty);

      gesture = await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(), closeTo(0.98, 0.001));
      expect(haptics, isEmpty);
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(scale(), 1);
      await gesture.up();
      await tester.pumpAndSettle();

      gesture = await tester.startGesture(tester.getCenter(target));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(
        find.byKey(const ValueKey('long-press-bubble-bounce')),
        findsOneWidget,
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(
        find.byKey(const ValueKey('long-press-bubble-bounce')),
        findsNothing,
      );
    },
  );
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

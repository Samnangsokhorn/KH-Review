import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/view_models/chat_voice_playback_controller.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/message_list/chat_message_list.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  testWidgets(
    'Select menu enters mode and tapping another message toggles it',
    (tester) async {
      MockChatData.initialize();
      await initializeDateFormatting('en_US');
      Get.testMode = true;
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      Get.put(AppTranslationController());
      Get.put(ChatVoicePlaybackController());
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      addTearDown(Get.reset);
      var selecting = false;
      final selected = <String>{};
      final messages = ['newer', 'older']
          .map(
            (id) => ChatMessage(
              id: id,
              clientMessageId: id,
              conversationId: 'conversation-1',
              senderId: 'me',
              content: id,
              createdAt: DateTime(2026),
              attachments: const [],
              reactions: const [],
              sendingStatus: SendingStatus.delivered,
            ),
          )
          .toList();
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslation(),
          locale: AppTranslation.localeENG,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                AppSize.init(context);
                return ChatMessageList(
                  conversation: MockChatData.mekongHotel,
                  currentUserId: 'me',
                  messages: messages,
                  pinnedMessages: const [],
                  hasMore: false,
                  isLoadingMore: false,
                  onLoadMore: () async {},
                  onEnsureMessageLoaded: (_) async => true,
                  onReply: (_) {},
                  onEdit: (_) {},
                  onTogglePin: (_) {},
                  onUnpinAll: () {},
                  onDelete: (_, _) {},
                  onForward: (_, _) async {},
                  onReaction: (_, _) {},
                  deleteForEveryoneName: 'Recipient',
                  isSelecting: selecting,
                  selectedMessageIds: selected.toSet(),
                  onSelect: (message) => setState(() {
                    selecting = true;
                    if (!selected.add(message.clientMessageId)) {
                      selected.remove(message.clientMessageId);
                    }
                  }),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.longPress(find.text('newer').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(selected, {'newer'});
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('select-message-older')));
      await tester.pumpAndSettle();
      expect(selected, {'newer', 'older'});
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('select-message-newer')));
      await tester.pumpAndSettle();
      expect(selected, {'older'});
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}

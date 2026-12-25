import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/view_models/chat_voice_playback_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/message_list/chat_message_list.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUp(() async {
    MockChatData.initialize();
    await initializeDateFormatting('en_US');
    Get.testMode = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    Get.put(AppTranslationController());
    Get.put(ChatVoicePlaybackController());
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  tearDown(Get.reset);

  testWidgets('banner taps navigate through pinned messages and wrap around', (
    tester,
  ) async {
    final pinnedMessages = ValueNotifier([
      _message('a', 'Pinned message A'),
      _message('b', 'Pinned message B'),
      _message('c', 'Pinned message C'),
    ]);
    addTearDown(pinnedMessages.dispose);
    final navigatedIds = <String>[];

    await _pumpMessageList(
      tester,
      pinnedMessages: pinnedMessages,
      onEnsureMessageLoaded: (id) async {
        navigatedIds.add(id);
        return false;
      },
    );

    expect(find.text('Pinned message A'), findsOneWidget);

    await tester.tap(find.text('Pinned message A'));
    await tester.pump();
    expect(navigatedIds, ['a']);
    expect(find.text('Pinned message B'), findsOneWidget);

    await tester.tap(find.text('Pinned message B'));
    await tester.pump();
    expect(navigatedIds, ['a', 'b']);
    expect(find.text('Pinned message C'), findsOneWidget);

    await tester.tap(find.text('Pinned message C'));
    await tester.pump();
    expect(navigatedIds, ['a', 'b', 'c']);
    expect(find.text('Pinned message A'), findsOneWidget);
  });

  testWidgets('a single pinned message remains selected after a banner tap', (
    tester,
  ) async {
    final pinnedMessages = ValueNotifier([_message('a', 'Pinned message A')]);
    addTearDown(pinnedMessages.dispose);
    final navigatedIds = <String>[];

    await _pumpMessageList(
      tester,
      pinnedMessages: pinnedMessages,
      onEnsureMessageLoaded: (id) async {
        navigatedIds.add(id);
        return false;
      },
    );

    await tester.tap(find.text('Pinned message A'));
    await tester.pump();

    expect(navigatedIds, ['a']);
    expect(find.text('Pinned message A'), findsOneWidget);
  });

  testWidgets('rapid taps do not advance while pinned navigation is pending', (
    tester,
  ) async {
    final pinnedMessages = ValueNotifier([
      _message('a', 'Pinned message A'),
      _message('b', 'Pinned message B'),
    ]);
    addTearDown(pinnedMessages.dispose);
    final navigation = Completer<bool>();
    final navigatedIds = <String>[];

    await _pumpMessageList(
      tester,
      pinnedMessages: pinnedMessages,
      onEnsureMessageLoaded: (id) {
        navigatedIds.add(id);
        return navigation.future;
      },
    );

    await tester.tap(find.text('Pinned message A'));
    await tester.pump();
    await tester.tap(find.text('Pinned message A'));
    await tester.pump();

    expect(navigatedIds, ['a']);
    expect(find.text('Pinned message A'), findsOneWidget);

    navigation.complete(false);
    await tester.pump();
    expect(find.text('Pinned message B'), findsOneWidget);
  });

  testWidgets('preview button still opens the full pinned-message sheet', (
    tester,
  ) async {
    final pinnedMessages = ValueNotifier([
      _message('a', 'Pinned message A'),
      _message('b', 'Pinned message B'),
    ]);
    addTearDown(pinnedMessages.dispose);

    await _pumpMessageList(
      tester,
      pinnedMessages: pinnedMessages,
      onEnsureMessageLoaded: (_) async => false,
    );

    await tester.tap(
      find.byKey(const ValueKey('pinned-message-preview-button')),
    );
    await tester.pumpAndSettle();

    final sheet = find.byKey(const ValueKey('pinned-messages-sheet'));
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('Pinned message A')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Pinned message B')),
      findsOneWidget,
    );
  });

  testWidgets('removing the selected pin during navigation keeps valid state', (
    tester,
  ) async {
    final messageA = _message('a', 'Pinned message A');
    final messageB = _message('b', 'Pinned message B');
    final messageC = _message('c', 'Pinned message C');
    final pinnedMessages = ValueNotifier([messageA, messageB, messageC]);
    addTearDown(pinnedMessages.dispose);
    final navigation = Completer<bool>();

    await _pumpMessageList(
      tester,
      pinnedMessages: pinnedMessages,
      onEnsureMessageLoaded: (_) => navigation.future,
    );

    await tester.tap(find.text('Pinned message A'));
    await tester.pump();
    pinnedMessages.value = [messageC, messageB];
    await tester.pump();
    expect(find.text('Pinned message C'), findsOneWidget);

    navigation.complete(false);
    await tester.pump();

    expect(find.text('Pinned message C'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'pin updates preserve the selected message and keep a valid index',
    (tester) async {
      final messageA = _message('a', 'Pinned message A');
      final messageB = _message('b', 'Pinned message B');
      final messageC = _message('c', 'Pinned message C');
      final pinnedMessages = ValueNotifier([messageA, messageB, messageC]);
      addTearDown(pinnedMessages.dispose);

      await _pumpMessageList(
        tester,
        pinnedMessages: pinnedMessages,
        onEnsureMessageLoaded: (_) async => false,
      );

      await tester.tap(find.text('Pinned message A'));
      await tester.pump();
      expect(find.text('Pinned message B'), findsOneWidget);

      pinnedMessages.value = [messageC, messageB, messageA];
      await tester.pump();
      expect(find.text('Pinned message B'), findsOneWidget);

      pinnedMessages.value = [messageC, messageA];
      await tester.pump();
      expect(find.text('Pinned message A'), findsOneWidget);

      pinnedMessages.value = [];
      await tester.pump();
      expect(find.text('Pinned message A'), findsNothing);

      pinnedMessages.value = [messageC];
      await tester.pump();
      expect(find.text('Pinned message C'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpMessageList(
  WidgetTester tester, {
  required ValueNotifier<List<ChatMessage>> pinnedMessages,
  required Future<bool> Function(String) onEnsureMessageLoaded,
}) async {
  await tester.pumpWidget(
    GetMaterialApp(
      translations: AppTranslation(),
      locale: AppTranslation.localeENG,
      home: Scaffold(
        body: ValueListenableBuilder<List<ChatMessage>>(
          valueListenable: pinnedMessages,
          builder: (context, pins, _) {
            AppSize.init(context);
            return ChatMessageList(
              conversation: MockChatData.mekongHotel,
              currentUserId: 'me',
              messages: const [],
              pinnedMessages: pins,
              hasMore: false,
              isLoadingMore: false,
              onLoadMore: () async {},
              onEnsureMessageLoaded: onEnsureMessageLoaded,
              onReply: (_) {},
              onEdit: (_) {},
              onTogglePin: (_) {},
              onUnpinAll: () {},
              onDelete: (_, _) {},
              onForward: (_, _) async {},
              onReaction: (_, _) {},
              deleteForEveryoneName: 'Recipient',
            );
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

ChatMessage _message(String id, String content) {
  return ChatMessage(
    id: id,
    clientMessageId: id,
    conversationId: 'conversation-1',
    senderId: 'me',
    content: content,
    createdAt: DateTime(2026),
    attachments: const [],
    reactions: const [],
    sendingStatus: SendingStatus.delivered,
    isPinned: true,
  );
}

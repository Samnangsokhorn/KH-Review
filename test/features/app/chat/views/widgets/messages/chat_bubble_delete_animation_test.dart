import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_bubble.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/reaction_summary.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  setUpAll(() => initializeDateFormatting('en_US'));
  tearDown(Get.reset);

  testWidgets('message deletion animates both deletion modes', (tester) async {
    Get.put(AppTranslationController());
    var message = _message('morph', 'A message that will be replaced');
    var localMessage = _message('local', 'A message that will be deleted');
    final deletions = <bool>[];
    final reactions = <String>[];
    late StateSetter rebuild;

    await tester.pumpWidget(
      _TestApp(
        child: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChatBubble(
                  key: const ValueKey('morph-message'),
                  data: message,
                  isMine: true,
                  showTail: true,
                  deleteForEveryoneName: 'Recipient',
                ),
                ChatBubble(
                  key: const ValueKey('local-message'),
                  data: localMessage,
                  isMine: true,
                  showTail: true,
                  deleteForEveryoneName: 'Recipient',
                  onDelete: (_, deleteForEveryone) {
                    deletions.add(deleteForEveryone);
                  },
                  onReaction: (_, emoji) {
                    reactions.add(emoji);
                    final hasReaction = localMessage.reactions.any(
                      (reaction) =>
                          reaction.userId == 'current-user-id' &&
                          reaction.emoji == emoji,
                    );
                    rebuild(() {
                      localMessage = localMessage.copyWith(
                        reactions: hasReaction
                            ? const []
                            : [
                                MessageReaction(
                                  id: 'quick-reaction',
                                  userId: 'current-user-id',
                                  emoji: emoji,
                                  createdAt: DateTime(2026),
                                ),
                              ],
                      );
                    });
                  },
                ),
              ],
            );
          },
        ),
      ),
    );

    AnimatedCrossFade crossFade() => tester
        .widgetList<AnimatedCrossFade>(
          find.byKey(const ValueKey('delete-for-everyone-cross-fade')),
        )
        .first;

    expect(crossFade().crossFadeState, CrossFadeState.showFirst);
    expect(find.byType(ReactionSummary), findsNWidgets(4));

    Finder doubleTapArea() => find.descendant(
      of: find.byKey(const ValueKey('local-message')),
      matching: find.byKey(const ValueKey('chat-bubble-double-tap-area')),
    );
    Offset emptySpaceTapPosition() {
      final area = tester.getRect(doubleTapArea());
      return Offset(area.left + 4, area.center.dy);
    }

    expect(tester.getSize(doubleTapArea()).width, 400);

    await tester.tapAt(emptySpaceTapPosition());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(emptySpaceTapPosition());
    await tester.pump();

    expect(reactions, isEmpty);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('local-message')),
        matching: find.byKey(const ValueKey('double-tap-heart-animation')),
      ),
      findsOneWidget,
    );
    final summary = find
        .descendant(
          of: find.byKey(const ValueKey('local-message')),
          matching: find.byType(ReactionSummary),
        )
        .first;
    final summaryRect = tester.getRect(summary);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getRect(summary), summaryRect);

    await tester.pumpAndSettle();
    expect(reactions, ['❤️']);
    expect(
      find.byKey(const ValueKey('double-tap-heart-animation')),
      findsNothing,
    );

    await tester.tapAt(emptySpaceTapPosition());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(emptySpaceTapPosition());
    await tester.pump();

    expect(reactions, ['❤️']);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('local-message')),
        matching: find.byKey(
          const ValueKey('quick-reaction-removal-animation'),
        ),
      ),
      findsWidgets,
    );
    expect(
      find.byKey(const ValueKey('quick-reaction-animation-capsule')),
      findsNothing,
    );

    await tester.pumpAndSettle();
    expect(reactions, ['❤️', '❤️']);

    rebuild(() {
      message = message.copyWith(deletedAt: DateTime(2026));
    });
    await tester.pump();

    expect(crossFade().crossFadeState, CrossFadeState.showSecond);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('morph-message')),
        matching: find.byType(ReactionSummary),
      ),
      findsNothing,
    );

    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pump(const Duration(milliseconds: 140));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('morph-message')),
        matching: find.text(LocaleKeys.thisMessageWasDeleted.tr),
      ),
      findsOneWidget,
    );

    await tester.longPress(
      find.textContaining('A message that will be deleted', findRichText: true),
    );
    await tester.pumpAndSettle();
    expect(find.text(LocaleKeys.delete.tr), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(LocaleKeys.delete.tr), findsNothing);
    expect(
      find.textContaining('A message that will be deleted', findRichText: true),
      findsOneWidget,
    );

    await tester.longPress(
      find.textContaining('A message that will be deleted', findRichText: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(LocaleKeys.delete.tr).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(LocaleKeys.delete.tr).last);
    await tester.pump();

    expect(deletions, isEmpty);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('local-message')),
        matching: find.byType(ReactionSummary),
      ),
      findsNothing,
    );

    await tester.pump(const Duration(milliseconds: 120));
    final opacity = tester.widget<Opacity>(
      find.descendant(
        of: find.byKey(const ValueKey('local-message')),
        matching: find.byKey(const ValueKey('delete-for-me-opacity')),
      ),
    );
    expect(opacity.opacity, greaterThan(0));
    expect(opacity.opacity, lessThan(1));
    expect(deletions, isEmpty);

    await tester.pump(const Duration(milliseconds: 120));
    expect(deletions, [false]);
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

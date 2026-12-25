import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/chat_sticker.dart';
import 'package:travel_project/features/app/chat/services/chat_recent_sticker_service.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_sticker_picker.dart';
import 'package:travel_project/core/theme/app_theme_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    Get.put(AppThemeController());
  });

  tearDown(Get.reset);

  Widget picker() {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 400,
          height: 320,
          child: ChatStickerPicker(onStickerSelected: (_) {}),
        ),
      ),
    );
  }

  testWidgets('keeps sticker packs separate and hides empty recent tab', (
    tester,
  ) async {
    await tester.pumpWidget(picker());
    await tester.pump();

    expect(find.byKey(const ValueKey('recent-sticker-pack-tab')), findsNothing);
    expect(find.bySemanticsLabel('Sticker pack 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Sticker pack 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Send 👋 sticker'), findsOneWidget);
    expect(find.bySemanticsLabel('Send 😭 sticker'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Sticker pack 2'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Send 👋 sticker'), findsNothing);
    expect(find.bySemanticsLabel('Send 😭 sticker'), findsOneWidget);
  });

  testWidgets('uses a five-column Telegram-style sticker grid', (tester) async {
    await tester.pumpWidget(picker());
    await tester.pump();

    final grid = tester.widget<SliverGrid>(
      find.byKey(const ValueKey('chat-sticker-grid')),
    );
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

    expect(delegate.crossAxisCount, 5);
    expect(find.byKey(const ValueKey('chat-sticker-sheet')), findsOneWidget);
  });

  testWidgets('shows recent tab when sticker history exists', (tester) async {
    await ChatRecentStickerService.promote(
      const ChatSticker(
        emoji: '👋',
        url: 'https://example.com/recent-wave.webp',
      ),
    );
    expect(await ChatRecentStickerService.load(), hasLength(1));

    await tester.pumpWidget(picker());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('recent-sticker-pack-tab')),
      findsOneWidget,
    );
  });
}

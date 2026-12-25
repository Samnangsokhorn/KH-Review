import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_project/features/app/chat/models/chat_sticker.dart';
import 'package:travel_project/features/app/chat/services/chat_recent_sticker_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('recent stickers are empty until a sticker is sent', () async {
    expect(await ChatRecentStickerService.load(), isEmpty);
  });

  test('promote persists newest-first deduplicated stickers', () async {
    const wave = ChatSticker(emoji: '👋', url: 'https://example.com/wave.webp');
    const laugh = ChatSticker(
      emoji: '😂',
      url: 'https://example.com/laugh.webp',
    );

    await ChatRecentStickerService.promote(wave);
    await ChatRecentStickerService.promote(laugh);
    await ChatRecentStickerService.promote(wave);

    expect(await ChatRecentStickerService.load(), [wave, laugh]);
  });

  test('load skips corrupt and duplicate saved stickers', () async {
    const wave = ChatSticker(emoji: '👋', url: 'https://example.com/wave.webp');
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          ChatRecentStickerService.storageKey: [
            'not json',
            jsonEncode(wave.toJson()),
            jsonEncode(wave.toJson()),
          ],
        });

    expect(await ChatRecentStickerService.load(), [wave]);
  });
}

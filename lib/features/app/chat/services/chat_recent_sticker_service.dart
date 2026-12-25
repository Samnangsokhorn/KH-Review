import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_project/features/app/chat/models/chat_sticker.dart';

class ChatRecentStickerService {
  const ChatRecentStickerService._();

  static const storageKey = 'chat_recent_stickers';
  static const maximumRecentStickers = 12;

  static SharedPreferencesAsync get _preferences => SharedPreferencesAsync();
  static Future<void> _promotionQueue = Future.value();

  static Future<List<ChatSticker>> load() async {
    final storedStickers =
        await _preferences.getStringList(storageKey) ?? const <String>[];
    final stickers = <ChatSticker>[];
    final seenUrls = <String>{};

    for (final storedSticker in storedStickers) {
      try {
        final sticker = ChatSticker.tryFromJson(jsonDecode(storedSticker));
        if (sticker == null || !seenUrls.add(sticker.url)) continue;
        stickers.add(sticker);
        if (stickers.length == maximumRecentStickers) break;
      } on FormatException {
        // Ignore old or corrupt entries without hiding the rest of the list.
      }
    }

    return stickers;
  }

  static Future<void> promote(ChatSticker sticker) {
    final promotion = _promotionQueue.then((_) => _promote(sticker));
    _promotionQueue = promotion.catchError((Object _) {});
    return promotion;
  }

  static Future<void> _promote(ChatSticker sticker) async {
    final recentStickers = await load();
    final updatedStickers = <ChatSticker>[
      sticker,
      ...recentStickers.where(
        (recentSticker) => recentSticker.url != sticker.url,
      ),
    ].take(maximumRecentStickers).toList(growable: false);

    await _preferences.setStringList(
      storageKey,
      updatedStickers.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}

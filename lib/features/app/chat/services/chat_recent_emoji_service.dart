import 'package:shared_preferences/shared_preferences.dart';

class ChatRecentEmojiService {
  const ChatRecentEmojiService._();

  static const _storageKey = 'chat_recent_reaction_emojis';
  static const _maximumRecentEmojis = 7;

  static final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static List<String>? _cachedEmojis;

  static List<String>? get cachedEmojis => _cachedEmojis;

  static Future<List<String>> load() async {
    final cachedEmojis = _cachedEmojis;
    if (cachedEmojis != null) return cachedEmojis;

    final storedEmojis =
        await _preferences.getStringList(_storageKey) ?? const <String>[];
    final emojis = storedEmojis
        .where((emoji) => emoji.trim().isNotEmpty)
        .toSet()
        .take(_maximumRecentEmojis)
        .toList(growable: false);

    _cachedEmojis = emojis;
    return emojis;
  }

  static Future<void> promote(String emoji) async {
    final recentEmojis = await load();
    final updatedEmojis = <String>[
      emoji,
      ...recentEmojis.where((recentEmoji) => recentEmoji != emoji),
    ].take(_maximumRecentEmojis).toList(growable: false);

    _cachedEmojis = updatedEmojis;
    await _preferences.setStringList(_storageKey, updatedEmojis);
  }
}

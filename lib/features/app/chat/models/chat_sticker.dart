class ChatSticker {
  const ChatSticker({required this.emoji, required this.url});

  final String emoji;
  final String url;

  Map<String, String> toJson() => {'emoji': emoji, 'url': url};

  static ChatSticker? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;

    final emoji = json['emoji'];
    final url = json['url'];
    if (emoji is! String || emoji.trim().isEmpty) return null;
    if (url is! String || url.trim().isEmpty) return null;

    return ChatSticker(emoji: emoji, url: url);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatSticker && other.emoji == emoji && other.url == url;

  @override
  int get hashCode => Object.hash(emoji, url);
}

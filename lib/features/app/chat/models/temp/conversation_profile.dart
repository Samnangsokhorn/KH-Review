class ConversationProfile {
  const ConversationProfile({required this.name, this.imageUrl, this.subtitle});

  final String name;
  final String? imageUrl;
  final String? subtitle;

  factory ConversationProfile.fromJson(Map<String, dynamic> json) {
    return ConversationProfile(
      name: json['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      subtitle: json['subtitle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'imageUrl': imageUrl, 'subtitle': subtitle};
  }
}

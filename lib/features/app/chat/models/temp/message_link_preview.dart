class MessageLinkPreview {
  const MessageLinkPreview({
    required this.url,
    required this.title,
    this.siteName,
    this.description,
    this.imageUrl,
  });

  final String url;
  final String title;
  final String? siteName;
  final String? description;
  final String? imageUrl;

  factory MessageLinkPreview.fromJson(Map<String, dynamic> json) {
    return MessageLinkPreview(
      url: json['url'] as String,
      title: json['title'] as String,
      siteName: json['siteName'] as String?,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'title': title,
      'siteName': siteName,
      'description': description,
      'imageUrl': imageUrl,
    };
  }
}

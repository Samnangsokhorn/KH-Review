import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';

class MessagePage {
  const MessagePage({
    required this.messages,
    required this.hasMore,
    this.nextCursor,
  });

  final List<ChatMessage> messages;
  final String? nextCursor;
  final bool hasMore;

  factory MessagePage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>? ?? const [];

    return MessagePage(
      messages: data
          .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': messages.map((message) => message.toJson()).toList(),
      'nextCursor': nextCursor,
      'hasMore': hasMore,
    };
  }

  MessagePage copyWith({
    List<ChatMessage>? messages,
    String? nextCursor,
    bool? hasMore,
  }) {
    return MessagePage(
      messages: messages ?? this.messages,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

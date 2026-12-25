import 'package:travel_project/features/app/chat/models/temp/chat_user.dart';

class MessageReaction {
  const MessageReaction({
    required this.id,
    required this.userId,
    required this.emoji,
    required this.createdAt,
    this.user,
  });

  final String id;
  final String userId;
  final String emoji;
  final DateTime createdAt;
  final ChatUser? user;

  factory MessageReaction.fromJson(Map<String, dynamic> json) {
    return MessageReaction(
      id: json['id'] as String,
      userId: json['userId'] as String,
      emoji: json['emoji'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      user: json['user'] is Map
          ? ChatUser.fromJson(Map<String, dynamic>.from(json['user'] as Map))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'emoji': emoji,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'user': user?.toJson(),
    };
  }
}

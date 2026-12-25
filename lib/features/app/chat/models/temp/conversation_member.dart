import 'package:travel_project/features/app/chat/models/temp/chat_user.dart';
import 'package:travel_project/core/utils/enum/conversation_member_role.dart';

class ConversationMember {
  const ConversationMember({
    required this.id,
    required this.userId,
    required this.role,
    required this.joinedAt,
    required this.user,
    this.lastReadMessageId,
  });

  final String id;
  final String userId;
  final ConversationMemberRole role;
  final DateTime joinedAt;
  final String? lastReadMessageId;
  final ChatUser user;

  factory ConversationMember.fromJson(Map<String, dynamic> json) {
    return ConversationMember(
      id: json['id'] as String,
      userId: json['userId'] as String,
      role: ConversationMemberRole.fromJson(json['role'] as String?),
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      lastReadMessageId: json['lastReadMessageId'] as String?,
      user: ChatUser.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'role': role.name,
      'joinedAt': joinedAt.toUtc().toIso8601String(),
      'lastReadMessageId': lastReadMessageId,
      'user': user.toJson(),
    };
  }
}

import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/conversation_member.dart';
import 'package:travel_project/features/app/chat/models/temp/conversation_profile.dart';
import 'package:travel_project/core/utils/enum/conversation_type.dart';

class Conversation {
  const Conversation({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    required this.members,
    required this.profile,
    required this.messages,
    required this.unreadCount,
    this.groupId,
    this.group,
  });

  final String id;
  final ConversationType type;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? groupId;

  final Map<String, dynamic>? group;

  final List<ConversationMember> members;
  final ConversationProfile profile;

  final List<ChatMessage> messages;

  final int unreadCount;

  ChatMessage? get latestMessage {
    return messages.isEmpty ? null : messages.first;
  }

  ConversationMember? memberForUser(String userId) {
    return members.where((member) => member.userId == userId).firstOrNull;
  }

  String displayNameForUser(String userId, {String? fallback}) {
    return memberForUser(userId)?.user.name ?? fallback ?? profile.name;
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      type: ConversationType.fromJson(json['type'] as String?),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      groupId: json['groupId'] as String?,
      group: json['group'] is Map
          ? Map<String, dynamic>.from(json['group'] as Map)
          : null,
      members: (json['members'] as List<dynamic>? ?? const [])
          .map(
            (item) => ConversationMember.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      profile: ConversationProfile.fromJson(
        Map<String, dynamic>.from(
          json['profile'] as Map? ?? const <String, dynamic>{},
        ),
      ),
      messages: (json['messages'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                ChatMessage.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'groupId': groupId,
      'group': group,
      'members': members.map((member) => member.toJson()).toList(),
      'profile': profile.toJson(),
      'messages': messages.map((message) => message.toJson()).toList(),
      'unreadCount': unreadCount,
    };
  }

  Conversation copyWith({
    String? id,
    ConversationType? type,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? groupId,
    Map<String, dynamic>? group,
    List<ConversationMember>? members,
    ConversationProfile? profile,
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      groupId: groupId ?? this.groupId,
      group: group ?? this.group,
      members: members ?? this.members,
      profile: profile ?? this.profile,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

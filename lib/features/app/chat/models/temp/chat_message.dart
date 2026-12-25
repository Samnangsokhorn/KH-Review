import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/message_link_preview.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
import 'package:travel_project/features/app/chat/models/temp/message_sender.dart';
import 'package:travel_project/features/app/chat/models/temp/reply_message.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.clientMessageId,
    required this.conversationId,
    required this.senderId,
    required this.createdAt,
    required this.attachments,
    required this.reactions,
    required this.sendingStatus,
    this.content,
    this.editedAt,
    this.deletedAt,
    this.replyToId,
    this.sender,
    this.replyTo,
    this.linkPreview,
    this.location,
    this.isPinned = false,
    this.isAutomatic = false,
  });

  final String id;
  final String clientMessageId;
  final String conversationId;
  final String senderId;

  final String? content;

  final DateTime createdAt;
  final DateTime? editedAt;
  final DateTime? deletedAt;

  final String? replyToId;
  final MessageSender? sender;
  final ReplyMessage? replyTo;
  final MessageLinkPreview? linkPreview;
  final ChatLocation? location;
  final bool isPinned;
  final bool isAutomatic;

  final List<MessageAttachment> attachments;
  final List<MessageReaction> reactions;
  final SendingStatus sendingStatus;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      clientMessageId: json['clientMessageId'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      content: json['content'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      editedAt: _parseDateTime(json['editedAt']),
      deletedAt: _parseDateTime(json['deletedAt']),
      sendingStatus: SendingStatus.fromJson(json['sendingStatus'] as String?),
      replyToId: json['replyToId'] as String?,
      sender: json['sender'] is Map<String, dynamic>
          ? MessageSender.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
      replyTo: json['replyTo'] is Map<String, dynamic>
          ? ReplyMessage.fromJson(json['replyTo'] as Map<String, dynamic>)
          : null,
      linkPreview: json['linkPreview'] is Map<String, dynamic>
          ? MessageLinkPreview.fromJson(
              json['linkPreview'] as Map<String, dynamic>,
            )
          : null,
      location: json['location'] is Map<String, dynamic>
          ? ChatLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      isPinned: json['isPinned'] as bool? ?? false,
      isAutomatic: json['isAutomatic'] as bool? ?? false,
      attachments: (json['attachments'] as List<dynamic>? ?? const [])
          .map(
            (item) => MessageAttachment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      reactions: (json['reactions'] as List<dynamic>? ?? const [])
          .map((item) => MessageReaction.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientMessageId': clientMessageId,
      'conversationId': conversationId,
      'senderId': senderId,
      'content': content,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'editedAt': editedAt?.toUtc().toIso8601String(),
      'deletedAt': deletedAt?.toUtc().toIso8601String(),
      'sendingStatus': sendingStatus.name,
      'replyToId': replyToId,
      'sender': sender?.toJson(),
      'attachments': attachments.map((item) => item.toJson()).toList(),
      'replyTo': replyTo?.toJson(),
      'linkPreview': linkPreview?.toJson(),
      'location': location?.toJson(),
      'isPinned': isPinned,
      'isAutomatic': isAutomatic,
      'reactions': reactions.map((item) => item.toJson()).toList(),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? clientMessageId,
    String? conversationId,
    String? senderId,
    String? content,
    DateTime? createdAt,
    DateTime? editedAt,
    DateTime? deletedAt,
    String? replyToId,
    MessageSender? sender,
    ReplyMessage? replyTo,
    MessageLinkPreview? linkPreview,
    ChatLocation? location,
    List<MessageAttachment>? attachments,
    List<MessageReaction>? reactions,
    SendingStatus? sendingStatus,
    bool? isPinned,
    bool? isAutomatic,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      replyToId: replyToId ?? this.replyToId,
      sender: sender ?? this.sender,
      replyTo: replyTo ?? this.replyTo,
      linkPreview: linkPreview ?? this.linkPreview,
      location: location ?? this.location,
      attachments: attachments ?? this.attachments,
      reactions: reactions ?? this.reactions,
      sendingStatus: sendingStatus ?? this.sendingStatus,
      isPinned: isPinned ?? this.isPinned,
      isAutomatic: isAutomatic ?? this.isAutomatic,
    );
  }

  bool get isEdited => editedAt != null;

  bool get isDeleted => deletedAt != null;

  bool get hasAttachments => attachments.isNotEmpty;

  bool get hasSticker => attachments.any((attachment) => attachment.isSticker);

  bool get isReply => replyToId != null;

  bool get hasLinkPreview => linkPreview != null;

  bool get hasLocation => location != null;
}

DateTime? _parseDateTime(dynamic value) {
  if (value is! String || value.isEmpty) {
    return null;
  }

  return DateTime.tryParse(value);
}

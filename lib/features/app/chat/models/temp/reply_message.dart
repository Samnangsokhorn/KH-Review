import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/message_sender.dart';

class ReplyMessage {
  const ReplyMessage({
    required this.id,
    required this.attachments,
    this.content,
    this.sender,
    this.location,
  });

  final String id;
  final String? content;
  final MessageSender? sender;
  final ChatLocation? location;
  final List<MessageAttachment> attachments;

  factory ReplyMessage.fromJson(Map<String, dynamic> json) {
    return ReplyMessage(
      id: json['id'] as String,
      content: json['content'] as String?,
      sender: json['sender'] is Map<String, dynamic>
          ? MessageSender.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
      location: json['location'] is Map<String, dynamic>
          ? ChatLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      attachments: (json['attachments'] as List<dynamic>? ?? const [])
          .map(
            (item) => MessageAttachment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': sender?.toJson(),
      'location': location?.toJson(),
      'attachments': attachments.map((item) => item.toJson()).toList(),
    };
  }
}

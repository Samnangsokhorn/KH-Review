import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';

/// Returns the compact text used when another message is previewed.
String chatMessagePreviewText({
  required String fallback,
  required String locationLabel,
  String? content,
  ChatLocation? location,
  List<MessageAttachment> attachments = const [],
}) {
  final trimmedContent = content?.trim();
  if (trimmedContent != null && trimmedContent.isNotEmpty) {
    return trimmedContent;
  }

  if (location != null) {
    return locationLabel;
  }

  if (attachments case [final first, ...]) {
    return first.previewLabel;
  }

  return fallback;
}

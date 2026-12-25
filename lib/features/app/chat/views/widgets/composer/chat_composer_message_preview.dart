import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_message_preview_text.dart';
import 'package:travel_project/core/locale/locale_key.dart';

class ChatComposerMessagePreview extends StatelessWidget {
  const ChatComposerMessagePreview({
    super.key,
    required this.message,
    required this.onClose,
    this.title,
    this.closeTooltip = 'Cancel reply',
  });

  final ChatMessage message;
  final VoidCallback onClose;
  final String? title;
  final String closeTooltip;

  @override
  Widget build(BuildContext context) {
    final preview = chatMessagePreviewText(
      content: message.content,
      location: message.location,
      attachments: message.attachments,
      fallback: LocaleKeys.message.tr,
      locationLabel: LocaleKeys.location.tr,
    );
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 2, 0),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Padding(
              padding: const .only(top: 4),
              child: Row(
                crossAxisAlignment: .start,
                children: [
                  Container(
                    width: 3,
                    height: 34,
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const Gap(9),
                  Expanded(
                    child: Padding(
                      padding: const .only(top: 2),
                      child: SizedBox(
                        height: 30,
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: Text(
                                title ??
                                    message.sender?.name ??
                                    LocaleKeys.message.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: theme.primaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 16,
                              left: 0,
                              right: 0,
                              child: Text(
                                preview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: theme.textTheme.bodyMedium?.color,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Gap(24),

          IconButton(
            tooltip: closeTooltip,
            onPressed: onClose,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

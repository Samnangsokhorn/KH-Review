import 'dart:io';

import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/auth/auth.dart';

class StickerBubble extends StatelessWidget {
  const StickerBubble({super.key, required this.attachment});

  final MessageAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final width = attachment.width;
    final height = attachment.height;
    final aspectRatio =
        width != null && height != null && width > 0 && height > 0
        ? width / height
        : 1.0;

    final contentUrl = attachment.contentUrl?.trim();

    return Semantics(
      label: 'Sticker ${attachment.originalName}',
      child: SizedBox(
        width: 176,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: contentUrl == null || contentUrl.isEmpty
              ? _EmojiSticker(emoji: attachment.originalName)
              : attachment.isNetworkContent
              ? CustomCachedImage(
                  image: contentUrl,
                  animatePlaceholder: false,
                  fit: BoxFit.contain,
                  memCacheWidth: 512,
                  memCacheHeight: 512,
                )
              : Image.file(
                  File(
                    Uri.tryParse(contentUrl)?.scheme == 'file'
                        ? Uri.parse(contentUrl).toFilePath()
                        : contentUrl,
                  ),
                  fit: BoxFit.contain,
                  cacheWidth: 512,
                  errorBuilder: (_, _, _) =>
                      _EmojiSticker(emoji: attachment.originalName),
                ),
        ),
      ),
    );
  }
}

class _EmojiSticker extends StatelessWidget {
  const _EmojiSticker({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(emoji, style: const TextStyle(fontSize: 120)),
      ),
    );
  }
}

import 'dart:io';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:travel_project/features/app/chat/models/chat_asset_picker_result.dart';
import 'package:travel_project/features/app/chat/models/chat_local_media.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/locale/locale_key.dart';

Future<ChatAssetPickerResult?> showChatPastedMediaDialog(
  BuildContext context, {
  required List<ChatLocalMedia> media,
  String? initialCaption,
}) {
  return showModalBottomSheet<ChatAssetPickerResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        ChatPastedMediaDialog(media: media, initialCaption: initialCaption),
  );
}

class ChatPastedMediaDialog extends StatefulWidget {
  const ChatPastedMediaDialog({
    super.key,
    required this.media,
    this.initialCaption,
  });

  final List<ChatLocalMedia> media;
  final String? initialCaption;

  @override
  State<ChatPastedMediaDialog> createState() => _ChatPastedMediaDialogState();
}

class _ChatPastedMediaDialogState extends State<ChatPastedMediaDialog> {
  late final TextEditingController _captionController = TextEditingController(
    text: widget.initialCaption,
  );
  final FocusNode _captionFocusNode = FocusNode();
  bool _showEmojiPicker = false;

  @override
  void dispose() {
    _captionController.dispose();
    _captionFocusNode.dispose();
    super.dispose();
  }

  void _toggleEmojiPicker() {
    setState(() => _showEmojiPicker = !_showEmojiPicker);
    if (_showEmojiPicker) _captionFocusNode.unfocus();
  }

  void _send() {
    final caption = _captionController.text.trim();
    Navigator.of(context).pop(
      ChatAssetPickerResult(
        localMedia: widget.media,
        caption: caption.isEmpty ? null : caption,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Cancel',
                      onPressed: Navigator.of(context).pop,
                      icon: const Icon(Icons.close_rounded),
                    ),
                    Expanded(
                      child: AppText(
                        text: widget.media.length == 1
                            ? LocaleKeys.sendMedia
                            : AppTranslationController.find.isENG
                            ? 'Send ${widget.media.length} media items'
                            : 'ផ្ញើឯកសារចំនួន ${widget.media.length}',
                        textAlign: TextAlign.center,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        enableResponsive: false,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.43,
                  ),
                  child: _PastedMediaGrid(media: widget.media),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 54),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Emoji',
                        onPressed: _toggleEmojiPicker,
                        icon: Icon(
                          _showEmojiPicker
                              ? Icons.keyboard_rounded
                              : Icons.sentiment_satisfied_alt_outlined,
                          size: 27,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _captionController,
                          focusNode: _captionFocusNode,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          onTap: () {
                            if (_showEmojiPicker) {
                              setState(() => _showEmojiPicker = false);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: '${LocaleKeys.addCaption.tr}...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 18,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: IconButton.filled(
                          tooltip: 'Send',
                          onPressed: _send,
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showEmojiPicker)
                SizedBox(
                  height: 260,
                  child: EmojiPicker(
                    textEditingController: _captionController,
                    config: Config(
                      height: null,
                      locale: Localizations.localeOf(context),
                      checkPlatformCompatibility: true,
                      categoryViewConfig: const CategoryViewConfig(
                        categoryIcons: CategoryIcons(),
                      ),
                      bottomActionBarConfig: const BottomActionBarConfig(
                        enabled: false,
                      ),
                      emojiViewConfig: const EmojiViewConfig(
                        columns: 7,
                        emojiSizeMax: 28,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PastedMediaGrid extends StatelessWidget {
  const _PastedMediaGrid({required this.media});

  final List<ChatLocalMedia> media;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = media.length == 1 ? 1 : 2;
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
      ),
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        return _PastedMediaTile(
          item: item,
          borderRadius: media.length == 1 ? 16 : 8,
        );
      },
    );
  }
}

class _PastedMediaTile extends StatelessWidget {
  const _PastedMediaTile({required this.item, required this.borderRadius});

  final ChatLocalMedia item;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isVideo = item.mimeType?.startsWith('video/') == true;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isVideo)
            _PastedVideoThumbnail(path: item.path)
          else
            Image.file(
              File(item.path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: Colors.black12,
                child: Icon(Icons.broken_image_outlined),
              ),
            ),
          if (isVideo)
            const Center(
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.black54,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 7,
            child: AppText(
              text: item.name,
              color: Colors.white,
              maxLine: 1,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              enableResponsive: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _PastedVideoThumbnail extends StatefulWidget {
  const _PastedVideoThumbnail({required this.path});

  final String path;

  @override
  State<_PastedVideoThumbnail> createState() => _PastedVideoThumbnailState();
}

class _PastedVideoThumbnailState extends State<_PastedVideoThumbnail> {
  late final Future<XFile> _thumbnail = VideoThumbnail.thumbnailFile(
    video: widget.path,
    maxWidth: 720,
    quality: 75,
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<XFile>(
      future: _thumbnail,
      builder: (context, snapshot) {
        final path = snapshot.data?.path;
        if (path == null) return const ColoredBox(color: Color(0xFF242424));
        return Image.file(File(path), fit: BoxFit.cover);
      },
    );
  }
}

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/views/screens/chat_media_preview_screen.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/utils/extension/duration_extension.dart';

class ChatMediaBubble extends StatelessWidget {
  const ChatMediaBubble({
    super.key,
    required this.message,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    required this.bubbleBackgroundColor,
    this.isSelecting = false,
    this.selectedAttachmentIds = const {},
    this.onToggleSelection,
  });

  final ChatMessage message;
  final BorderRadius borderRadius;
  final Color bubbleBackgroundColor;
  final bool isSelecting;
  final Set<String> selectedAttachmentIds;
  final ValueChanged<MessageAttachment>? onToggleSelection;

  @override
  Widget build(BuildContext context) {
    final media = message.attachments
        .where((attachment) => attachment.isMedia && attachment.hasContent)
        .toList(growable: false);

    if (media.isEmpty) return const SizedBox.shrink();

    final borderSide = BorderSide(color: bubbleBackgroundColor, width: 1);

    return Container(
      width: 280,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border(top: borderSide, left: borderSide, right: borderSide),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: _MediaLayout(
          attachments: media,
          isSelecting: isSelecting,
          selectedAttachmentIds: selectedAttachmentIds,
          onTap: (index) {
            if (isSelecting) {
              onToggleSelection?.call(media[index]);
            } else {
              _openPreview(context, media, index);
            }
          },
        ),
      ),
    );
  }

  void _openPreview(
    BuildContext context,
    List<MessageAttachment> media,
    int index,
  ) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 180),
        reverseTransitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: ChatMediaPreviewScreen(
            message: message,
            attachments: media,
            initialIndex: index,
          ),
        ),
      ),
    );
  }
}

class _MediaLayout extends StatelessWidget {
  const _MediaLayout({
    required this.attachments,
    required this.onTap,
    required this.isSelecting,
    required this.selectedAttachmentIds,
  });

  final List<MessageAttachment> attachments;
  final ValueChanged<int> onTap;
  final bool isSelecting;
  final Set<String> selectedAttachmentIds;

  @override
  Widget build(BuildContext context) {
    if (attachments.length == 1) {
      final attachment = attachments.first;
      final ratio = _aspectRatio(attachment).clamp(0.75, 1.5);
      return AspectRatio(
        aspectRatio: ratio,
        child: _MediaTile(
          attachment: attachment,
          onTap: () => onTap(0),
          isSelecting: isSelecting,
          selected: selectedAttachmentIds.contains(attachment.id),
        ),
      );
    }

    if (attachments.length == 2) {
      return SizedBox(
        height: 220,
        child: Row(
          children: [
            Expanded(child: _tile(0, right: 1)),
            Expanded(child: _tile(1)),
          ],
        ),
      );
    }

    if (attachments.length == 3) {
      return SizedBox(
        height: 280,
        child: Row(
          children: [
            Expanded(flex: 3, child: _tile(0, right: 1)),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Expanded(child: _tile(1, bottom: 1)),
                  Expanded(child: _tile(2)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return _albumGrid();
  }

  Widget _albumGrid() {
    final itemCounts = <int>[];
    if (attachments.length == 4) {
      itemCounts.addAll(const [2, 2]);
    } else {
      final firstRowCount = attachments.length % 3;
      itemCounts.add(firstRowCount == 0 ? 3 : firstRowCount);
      var remaining = attachments.length - itemCounts.first;
      while (remaining > 0) {
        itemCounts.add(remaining.clamp(0, 3));
        remaining -= itemCounts.last;
      }
    }

    var attachmentIndex = 0;
    final rowHeight = attachments.length <= 6 ? 140.0 : 104.0;
    return SizedBox(
      height: rowHeight * itemCounts.length,
      child: Column(
        children: [
          for (var rowIndex = 0; rowIndex < itemCounts.length; rowIndex++)
            Expanded(
              child: Row(
                children: [
                  for (
                    var columnIndex = 0;
                    columnIndex < itemCounts[rowIndex];
                    columnIndex++
                  )
                    Expanded(
                      child: _tile(
                        attachmentIndex++,
                        right: columnIndex == itemCounts[rowIndex] - 1 ? 0 : 1,
                        bottom: rowIndex == itemCounts.length - 1 ? 0 : 1,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _tile(int index, {double right = 0, double bottom = 0}) {
    return Padding(
      padding: EdgeInsets.only(right: right, bottom: bottom),
      child: _MediaTile(
        attachment: attachments[index],
        onTap: () => onTap(index),
        isSelecting: isSelecting,
        selected: selectedAttachmentIds.contains(attachments[index].id),
      ),
    );
  }

  double _aspectRatio(MessageAttachment attachment) {
    final width = attachment.width;
    final height = attachment.height;
    if (width == null || height == null || width <= 0 || height <= 0) return 1;
    return width / height;
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({
    required this.attachment,
    required this.onTap,
    required this.isSelecting,
    required this.selected,
  });

  final MessageAttachment attachment;
  final VoidCallback onTap;
  final bool isSelecting;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: isSelecting ? ValueKey('media-selection-${attachment.id}') : null,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (attachment.isVideo)
            attachment.thumbnailUrl?.trim().isNotEmpty == true
                ? CustomCachedImage(
                    image: attachment.thumbnailUrl!,
                    animatePlaceholder: false,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    memCacheWidth: 700,
                  )
                : const ColoredBox(color: Color(0xFF242424))
          else
            _ChatImage(attachment: attachment),
          if (attachment.isVideo)
            const IgnorePointer(
              child: Center(
                child: _MediaBadge(icon: Icons.play_arrow_rounded, size: 48),
              ),
            ),
          if (attachment.isVideo &&
              attachment.durationMs != null &&
              attachment.durationMs! > 0)
            Positioned(
              right: 8,
              bottom: 8,
              child: _MediaBadge(
                label: Duration(
                  milliseconds: attachment.durationMs!,
                ).formattedTime,
              ),
            ),
          if (attachment.isGif)
            const Positioned(
              left: 8,
              bottom: 8,
              child: _MediaBadge(label: 'GIF'),
            ),
          if (isSelecting) ...[
            Positioned.fill(
              child: ColoredBox(
                color: selected
                    ? Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.24)
                    : Colors.black.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.white,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 3)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatImage extends StatelessWidget {
  const _ChatImage({required this.attachment});

  final MessageAttachment attachment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cover fitting may need extra width for a landscape image in a tall
        // tile. Keep the previous decode budget when dimensions are unknown.
        final width = attachment.width;
        final height = attachment.height;
        final int cacheWidth;
        if (width != null &&
            height != null &&
            width > 0 &&
            height > 0 &&
            constraints.hasBoundedWidth &&
            constraints.hasBoundedHeight) {
          final coveredWidth = math.max(
            constraints.maxWidth,
            constraints.maxHeight * width / height,
          );
          cacheWidth = (coveredWidth * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(1, math.min(width, 900));
        } else {
          cacheWidth = 900;
        }
        return _buildImage(cacheWidth);
      },
    );
  }

  Widget _buildImage(int cacheWidth) {
    if (attachment.isNetworkContent) {
      return CustomCachedImage(
        image: attachment.contentUrl!,
        animatePlaceholder: false,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        memCacheWidth: cacheWidth,
      );
    }

    final path = _localPath(attachment.contentUrl!);
    return Image.file(
      File(path),
      cacheWidth: cacheWidth,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: Colors.black12,
        child: Center(child: Icon(Icons.broken_image_outlined)),
      ),
    );
  }
}

class _MediaBadge extends StatelessWidget {
  const _MediaBadge({this.icon, this.label, this.size = 36});

  final IconData? icon;
  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: label == null ? size : null,
      height: label == null ? size : null,
      padding: label == null
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, color: Colors.white, size: size * 0.72)
          : Text(
              label!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

String _localPath(String value) {
  final uri = Uri.tryParse(value);
  return uri?.scheme == 'file' ? uri!.toFilePath() : value;
}

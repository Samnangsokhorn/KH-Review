import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:open_filex/open_filex.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/services/chat_attachment_download_manager.dart';
import 'package:travel_project/features/app/chat/views/screens/chat_media_preview_screen.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatDocumentBubble extends StatelessWidget {
  const ChatDocumentBubble({
    super.key,
    required this.message,
    required this.attachments,
    required this.isMine,
    this.metadata,
  });

  final ChatMessage message;
  final List<MessageAttachment> attachments;
  final bool isMine;
  final Widget? metadata;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 230, maxWidth: 280),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < attachments.length; index++) ...[
            _DocumentRow(
              message: message,
              attachment: attachments[index],
              isMine: isMine,
              metadata: index == attachments.length - 1 ? metadata : null,
            ),
            if (index != attachments.length - 1)
              Divider(
                height: 17,
                color: (isMine ? Colors.white : Colors.black).withValues(
                  alpha: 0.12,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _DocumentRow extends StatefulWidget {
  const _DocumentRow({
    required this.message,
    required this.attachment,
    required this.isMine,
    this.metadata,
  });

  final ChatMessage message;
  final MessageAttachment attachment;
  final bool isMine;
  final Widget? metadata;

  @override
  State<_DocumentRow> createState() => _DocumentRowState();
}

class _DocumentRowState extends State<_DocumentRow> {
  late final ChatDownloadEntry _download = ChatAttachmentDownloadManager
      .instance
      .entryFor(widget.attachment);

  @override
  Widget build(BuildContext context) {
    final foreground = widget.isMine
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final accent = widget.isMine
        ? AppColors.white
        : Theme.of(context).primaryColor;

    final iconColor = widget.isMine
        ? Theme.of(context).primaryColor
        : AppColors.white;

    return AnimatedBuilder(
      animation: _download,
      builder: (context, _) {
        final metadata = [
          if (widget.attachment.fileExtension.isNotEmpty)
            widget.attachment.fileExtension,
          if (widget.attachment.formattedSize.isNotEmpty)
            widget.attachment.formattedSize,
          if (_download.status == ChatDownloadStatus.downloading)
            _download.progress == null
                ? 'Downloading'
                : '${(_download.progress! * 100).round()}%',
          if (_download.status == ChatDownloadStatus.failed) 'Download failed',
        ].join(' • ');

        return Semantics(
          button: widget.attachment.hasContent,
          label: _download.status == ChatDownloadStatus.cached
              ? 'Open document ${widget.attachment.originalName}'
              : 'Download document ${widget.attachment.originalName}',
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.attachment.hasContent ? _handleTap : null,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                  ),
                  alignment: Alignment.center,
                  child: _DownloadIcon(entry: _download, color: iconColor),
                ),
                const Gap(8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.attachment.originalName.isEmpty
                            ? 'Document'
                            : widget.attachment.originalName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (metadata.isNotEmpty || widget.metadata != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                metadata,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: foreground.withValues(alpha: 0.66),
                                  fontSize: 11.5,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            if (widget.metadata != null) ...[
                              const SizedBox(width: 6),
                              Flexible(child: widget.metadata!),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleTap() async {
    if (_isPreviewableMedia(widget.attachment)) {
      _openMediaPreview();
      return;
    }

    if (_download.status == ChatDownloadStatus.downloading ||
        _download.status == ChatDownloadStatus.checking) {
      return;
    }
    if (_download.status == ChatDownloadStatus.cached) {
      await _open();
      return;
    }
    try {
      await ChatAttachmentDownloadManager.instance.download(widget.attachment);
      await _open();
    } catch (_) {
      if (mounted) _showMessage('Could not open this file.');
    }
  }

  void _openMediaPreview() {
    final attachments = widget.message.attachments
        .where(_isPreviewableMedia)
        .map(_asPreviewMedia)
        .toList(growable: false);
    final initialIndex = attachments.indexWhere(
      (attachment) => attachment.id == widget.attachment.id,
    );
    if (attachments.isEmpty || initialIndex < 0) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatMediaPreviewScreen(
          message: widget.message,
          attachments: attachments,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Future<void> _open() async {
    final file = _download.file;
    if (file == null || !await file.exists()) {
      if (mounted) _showMessage('This file is no longer available.');
      return;
    }

    final result = await OpenFilex.open(
      file.path,
      type: widget.attachment.mimeType,
    );
    if (!mounted || result.type == ResultType.done) return;

    final message = switch (result.type) {
      ResultType.noAppToOpen => 'No app can open this file type.',
      ResultType.fileNotFound => 'This file is no longer available.',
      ResultType.permissionDenied =>
        'Permission is required to open this file.',
      ResultType.error => 'Could not open this file.',
      ResultType.done => null,
    };
    if (message != null) _showMessage(message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}

bool _isPreviewableMedia(MessageAttachment attachment) {
  final mimeType = attachment.mimeType?.toLowerCase() ?? '';
  final extension = attachment.fileExtension.toLowerCase();
  return mimeType.startsWith('image/') ||
      mimeType.startsWith('video/') ||
      const {
        'jpg',
        'jpeg',
        'png',
        'gif',
        'webp',
        'heic',
        'heif',
        'mp4',
        'mov',
        'm4v',
        'avi',
        'webm',
      }.contains(extension);
}

MessageAttachment _asPreviewMedia(MessageAttachment attachment) {
  final mimeType = attachment.mimeType?.toLowerCase() ?? '';
  final videoExtensions = {'mp4', 'mov', 'm4v', 'avi', 'webm'};
  final isVideo =
      mimeType.startsWith('video/') ||
      videoExtensions.contains(attachment.fileExtension.toLowerCase());

  return MessageAttachment(
    id: attachment.id,
    kind: isVideo ? AttachmentKind.VIDEO : AttachmentKind.IMAGE,
    originalName: attachment.originalName,
    waveform: attachment.waveform,
    mimeType: attachment.mimeType,
    size: attachment.size,
    durationMs: attachment.durationMs,
    width: attachment.width,
    height: attachment.height,
    createdAt: attachment.createdAt,
    contentUrl: attachment.contentUrl,
    thumbnailUrl: attachment.thumbnailUrl,
  );
}

class _DownloadIcon extends StatelessWidget {
  const _DownloadIcon({required this.entry, required this.color});

  final ChatDownloadEntry entry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    switch (entry.status) {
      case ChatDownloadStatus.checking:
        return SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        );
      case ChatDownloadStatus.downloading:
        return SizedBox.square(
          dimension: 27,
          child: CircularProgressIndicator(
            value: entry.progress,
            strokeWidth: 2.5,
            color: color,
            backgroundColor: color.withValues(alpha: 0.2),
          ),
        );
      case ChatDownloadStatus.cached:
        return SvgWidget(svg: AssetSVG.chatFile, color: color, width: 25);
      case ChatDownloadStatus.failed:
        return Icon(Icons.refresh_rounded, color: color, size: 25);
      case ChatDownloadStatus.idle:
        return Icon(Icons.download_rounded, color: color, size: 25);
    }
  }
}

import 'dart:async';
import 'dart:io';
import 'package:intl/intl.dart';
import '../../chat.dart';

class ChatMediaPreviewScreen extends StatefulWidget {
  const ChatMediaPreviewScreen({
    super.key,
    required this.message,
    required this.attachments,
    required this.initialIndex,
  });

  final ChatMessage message;
  final List<MessageAttachment> attachments;
  final int initialIndex;

  @override
  State<ChatMediaPreviewScreen> createState() => _ChatMediaPreviewScreenState();
}

class _ChatMediaPreviewScreenState extends State<ChatMediaPreviewScreen> {
  final GlobalKey _moreButtonKey = GlobalKey();
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  final Map<int, VideoPlayerController> _videoControllers = {};

  late int _currentIndex = widget.initialIndex;
  bool _showChrome = true;

  MessageAttachment get _currentAttachment => widget.attachments[_currentIndex];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.attachments.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final attachment = widget.attachments[index];
              return _DownloadedPreviewPage(
                key: ValueKey('preview-${attachment.id}'),
                attachment: attachment,
                isActive: index == _currentIndex,
                showControls: _showChrome,
                onSurfaceTap: _toggleChrome,
                onControllerReady: (controller) {
                  _videoControllers[index] = controller;
                  if (mounted && index == _currentIndex) setState(() {});
                },
              );
            },
          ),
          _ChromeOverlay(
            visible: _showChrome,
            alignment: Alignment.topCenter,
            child: _buildTopBar(context),
          ),
          _ChromeOverlay(
            visible: _showChrome,
            alignment: Alignment.bottomCenter,
            child: _buildBottomBar(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final senderName =
        widget.message.sender?.name ??
        (widget.message.senderId == 'current-user-id' ? 'You' : 'Media');
    final date = _currentAttachment.createdAt ?? widget.message.createdAt;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xD9000000), Color(0x00000000)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: Navigator.of(context).pop,
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              const SizedBox(width: 2),
              CircleAvatar(
                radius: 19,
                backgroundColor: Colors.white24,
                foregroundImage: _networkProvider(
                  widget.message.sender?.avatarUrl,
                ),
                child: Text(
                  senderName.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      senderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('MMM d, yyyy • h:mm a').format(date.toLocal()),
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.attachments.length > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    '${_currentIndex + 1} of ${widget.attachments.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              IconButton(
                key: _moreButtonKey,
                tooltip: 'More media actions',
                onPressed: _showActionMenu,
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final caption = widget.message.content?.trim();
    final videoController = _videoControllers[_currentIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 38),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xE6000000)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_currentAttachment.isVideo && videoController != null)
              _VideoTimeline(controller: videoController),
            if (caption != null && caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    caption,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            if (widget.attachments.length > 1)
              SizedBox(
                height: 64,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.attachments.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 5),
                  itemBuilder: (context, index) {
                    final selected = index == _currentIndex;
                    return GestureDetector(
                      onTap: () => _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: selected ? 54 : 46,
                        margin: EdgeInsets.symmetric(
                          vertical: selected ? 4 : 8,
                        ),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: selected ? Colors.white : Colors.white24,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: _PreviewThumbnail(
                            attachment: widget.attachments[index],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onPageChanged(int index) {
    _videoControllers[_currentIndex]?.pause();
    setState(() => _currentIndex = index);
  }

  void _toggleChrome() => setState(() => _showChrome = !_showChrome);

  Future<void> _copyMedia() async {
    // try {
    //   final mediaCount = await ChatMessageClipboardService.copyAttachment(
    //     _currentAttachment,
    //   );
    //   if (mounted) {
    //     _showMessage(
    //       mediaCount > 1
    //           ? '$mediaCount ${LocaleKeys.mediaItemsCopied.tr}'
    //           : LocaleKeys.messageCopied.tr,
    //     );
    //   }
    // } catch (error, stackTrace) {
    //   debugPrint('CHAT_CLIPBOARD: Copy attachment failed: $error');
    //   debugPrintStack(
    //     label: 'CHAT_CLIPBOARD: Copy attachment',
    //     stackTrace: stackTrace,
    //   );
    //   if (mounted) _showMessage(LocaleKeys.couldNotCopyThisMessage.tr);
    // }
  }

  Future<void> _saveCurrentMedia() async {
    try {
      final result = await ChatAttachmentDownloadManager.instance.saveToDevice(
        _currentAttachment,
      );
      if (!mounted || result == ChatSaveResult.cancelled) return;
      _showMessage(
        result == ChatSaveResult.saved
            ? LocaleKeys.savedToYourDevice.tr
            : LocaleKeys.photoLibraryPermissionRequired.tr,
      );
    } catch (_) {
      if (mounted) _showMessage(LocaleKeys.couldNotSaveThisMedia.tr);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _showActionMenu() async {
    final buttonBox =
        _moreButtonKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (buttonBox == null || overlayBox == null) return;

    final buttonTopLeft = buttonBox.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );
    final buttonBottomRight = buttonBox.localToGlobal(
      buttonBox.size.bottomRight(Offset.zero),
      ancestor: overlayBox,
    );
    final position = RelativeRect.fromRect(
      Rect.fromPoints(buttonTopLeft, buttonBottomRight),
      Offset.zero & overlayBox.size,
    );

    final action = await showMenu<_MediaPreviewAction>(
      context: context,
      position: position,
      color: Colors.white,
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      constraints: const BoxConstraints.tightFor(width: 190),
      items: [
        PopupMenuItem(
          value: _MediaPreviewAction.copy,
          padding: EdgeInsets.zero,
          child: _MediaActionItem(
            title: LocaleKeys.copy.tr,
            iconAsset: AssetSVG.copyOutline,
          ),
        ),
        PopupMenuItem(
          value: _MediaPreviewAction.save,
          padding: EdgeInsets.zero,
          child: _MediaActionItem(
            title: _currentAttachment.isVideo
                ? LocaleKeys.saveVideo.tr
                : LocaleKeys.saveImage.tr,
            iconAsset: AssetSVG.chatDownloadOutline,
          ),
        ),
      ],
    );
    if (!mounted || action == null) return;

    switch (action) {
      case _MediaPreviewAction.copy:
        await _copyMedia();
        return;
      case _MediaPreviewAction.save:
        await _saveCurrentMedia();
        return;
    }
  }
}

enum _MediaPreviewAction { copy, save }

class _MediaActionItem extends StatelessWidget {
  const _MediaActionItem({required this.title, this.icon, this.iconAsset})
    : assert(icon != null || iconAsset != null);

  final String title;
  final IconData? icon;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xCC202124);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          if (iconAsset != null)
            SvgWidget(svg: iconAsset!, width: 22, height: 22, color: color)
          else
            Icon(icon, size: 22, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DownloadedPreviewPage extends StatefulWidget {
  const _DownloadedPreviewPage({
    super.key,
    required this.attachment,
    required this.isActive,
    required this.showControls,
    required this.onSurfaceTap,
    required this.onControllerReady,
  });

  final MessageAttachment attachment;
  final bool isActive;
  final bool showControls;
  final VoidCallback onSurfaceTap;
  final ValueChanged<VideoPlayerController> onControllerReady;

  @override
  State<_DownloadedPreviewPage> createState() => _DownloadedPreviewPageState();
}

class _DownloadedPreviewPageState extends State<_DownloadedPreviewPage> {
  late final ChatDownloadEntry _download = ChatAttachmentDownloadManager
      .instance
      .entryFor(widget.attachment);

  @override
  void initState() {
    super.initState();
    unawaited(_downloadMedia());
  }

  Future<void> _downloadMedia() async {
    try {
      await ChatAttachmentDownloadManager.instance.download(widget.attachment);
    } catch (_) {
      // The entry carries the error state and renders the retry action.
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _download,
      builder: (context, _) {
        final file = _download.file;
        if (_download.status == ChatDownloadStatus.cached && file != null) {
          if (widget.attachment.isVideo) {
            return _PreviewVideo(
              file: file,
              isActive: widget.isActive,
              showControls: widget.showControls,
              onSurfaceTap: widget.onSurfaceTap,
              onControllerReady: widget.onControllerReady,
            );
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onSurfaceTap,
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: _PreviewImage(
                  attachment: widget.attachment,
                  fit: BoxFit.contain,
                  localFile: file,
                ),
              ),
            ),
          );
        }

        final failed = _download.status == ChatDownloadStatus.failed;
        return ColoredBox(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (failed)
                  IconButton.filled(
                    tooltip: 'Retry download',
                    onPressed: _downloadMedia,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white12,
                      fixedSize: const Size.square(58),
                    ),
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  )
                else
                  SizedBox.square(
                    dimension: 54,
                    child: CircularProgressIndicator(
                      value: _download.progress,
                      strokeWidth: 3,
                      color: Colors.white,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                const SizedBox(height: 13),
                Text(
                  failed
                      ? LocaleKeys.downloadFailed.tr
                      : _download.progress == null
                      ? LocaleKeys.downloading.tr
                      : '${(_download.progress! * 100).round()}%',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChromeOverlay extends StatelessWidget {
  const _ChromeOverlay({
    required this.visible,
    required this.alignment,
    required this.child,
  });

  final bool visible;
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          offset: visible
              ? Offset.zero
              : alignment == Alignment.topCenter
              ? const Offset(0, -0.15)
              : const Offset(0, 0.15),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: visible ? 1 : 0,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _PreviewVideo extends StatefulWidget {
  const _PreviewVideo({
    required this.file,
    required this.isActive,
    required this.showControls,
    required this.onSurfaceTap,
    required this.onControllerReady,
  });

  final File file;
  final bool isActive;
  final bool showControls;
  final VoidCallback onSurfaceTap;
  final ValueChanged<VideoPlayerController> onControllerReady;

  @override
  State<_PreviewVideo> createState() => _PreviewVideoState();
}

class _PreviewVideoState extends State<_PreviewVideo> {
  VideoPlayerController? _controller;

  @override
  void didUpdateWidget(covariant _PreviewVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive == widget.isActive) return;
    if (widget.isActive) {
      unawaited(_controller?.play());
    } else {
      unawaited(_controller?.pause());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: CustomVideoWidget(
            url: widget.file.path,
            videoSource: .file,
            autoPlay: false,
            isWithBoxFit: true,
            fit: BoxFit.contain,
            enablePlayPauseDependOnVisiblilty: false,
            onInit: (player) {
              _controller = player.controller;
              widget.onControllerReady(player.controller);
              if (widget.isActive) unawaited(player.controller.play());
            },
            onTap: (_) => widget.onSurfaceTap(),
          ),
        ),
        if (_controller != null)
          AnimatedBuilder(
            animation: _controller!,
            builder: (context, _) {
              final playing = _controller!.value.isPlaying;
              return Center(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 140),
                  opacity: widget.showControls || !playing ? 1 : 0,
                  child: IgnorePointer(
                    ignoring: !widget.showControls && playing,
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        fixedSize: const Size.square(58),
                      ),
                      onPressed: () {
                        if (playing) {
                          unawaited(_controller!.pause());
                        } else {
                          unawaited(_controller!.play());
                        }
                      },
                      icon: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _VideoTimeline extends StatelessWidget {
  const _VideoTimeline({required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final duration = controller.value.duration;
        final position = controller.value.position;
        final max = duration.inMilliseconds
            .toDouble()
            .clamp(1.0, double.infinity)
            .toDouble();
        final value = position.inMilliseconds
            .toDouble()
            .clamp(0.0, max)
            .toDouble();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              SizedBox(
                width: 38,
                child: Text(
                  position.formattedTime,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 13,
                    ),
                  ),
                  child: Slider(
                    value: value,
                    max: max,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white30,
                    onChanged: (value) => controller.seekTo(
                      Duration(milliseconds: value.round()),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 38,
                child: Text(
                  duration.formattedTime,
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PreviewThumbnail extends StatelessWidget {
  const _PreviewThumbnail({required this.attachment});

  final MessageAttachment attachment;

  @override
  Widget build(BuildContext context) {
    if (attachment.isVideo) {
      final thumbnail = attachment.thumbnailUrl?.trim();
      if (thumbnail != null && thumbnail.isNotEmpty) {
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomCachedImage(
              image: thumbnail,
              fit: BoxFit.cover,
              memCacheWidth: 240,
            ),
            const ColoredBox(color: Colors.black26),
            const Center(
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 25,
              ),
            ),
          ],
        );
      }
      return const ColoredBox(
        color: Color(0xFF303030),
        child: Center(
          child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 25),
        ),
      );
    }
    return _PreviewImage(attachment: attachment, fit: BoxFit.cover);
  }
}

class _PreviewImage extends StatelessWidget {
  const _PreviewImage({
    required this.attachment,
    required this.fit,
    this.localFile,
  });

  final MessageAttachment attachment;
  final BoxFit fit;
  final File? localFile;

  @override
  Widget build(BuildContext context) {
    if (localFile != null) {
      return Image.file(
        localFile!,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.white54),
        ),
      );
    }

    if (attachment.isNetworkContent) {
      return CustomCachedImage(
        image: attachment.contentUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        memCacheWidth: 1600,
      );
    }

    return Image.file(
      File(_localPath(attachment.contentUrl!)),
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.broken_image_outlined, color: Colors.white54),
      ),
    );
  }
}

ImageProvider<Object>? _networkProvider(String? value) {
  final url = value?.trim();
  if (url == null || url.isEmpty) return null;
  final uri = Uri.tryParse(url);
  if (uri?.scheme != 'http' && uri?.scheme != 'https') return null;
  return NetworkImage(url);
}

String _localPath(String value) {
  final uri = Uri.tryParse(value);
  return uri?.scheme == 'file' ? uri!.toFilePath() : value;
}

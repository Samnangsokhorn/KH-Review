import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/gestures.dart' show LongPressDownDetails;
import 'package:flutter/services.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
import 'package:travel_project/features/app/chat/services/chat_attachment_download_manager.dart';
import 'package:travel_project/features/app/chat/services/chat_message_clipboard_service.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_delete_message_dialog.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_forward_message_sheet.dart';
import 'package:travel_project/features/app/chat/views/widgets/overlays/action_menu.dart';
import 'package:travel_project/features/app/chat/views/widgets/overlays/emoji_menu.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/auth/auth.dart';
import 'package:travel_project/features/moment/moment.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';

import 'chat_bubble_content.dart';
export 'chat_bubble_content.dart' show reactionCapsuleInnerWidth;

class ChatBubble extends StatefulWidget {
  const ChatBubble({
    super.key,
    required this.data,
    required this.isMine,
    this.currentUserId = MockChatData.currentUserId,
    this.onRetry,
    this.onReply,
    this.onEdit,
    this.onReplyPreviewTap,
    this.onTogglePin,
    this.onDelete,
    this.onSelect,
    this.onToggleAttachmentSelection,
    this.onForward,
    this.onReaction,
    required this.deleteForEveryoneName,
    required this.showTail,
    this.showMetadata = true,
    this.isSelecting = false,
    this.selectedAttachmentIds = const {},
  });

  final ChatMessage data;
  final bool isMine;
  final String currentUserId;
  final VoidCallback? onRetry;
  final ValueChanged<ChatMessage>? onReply;
  final ValueChanged<ChatMessage>? onEdit;
  final ValueChanged<ChatMessage>? onSelect;
  final void Function(ChatMessage, MessageAttachment)?
  onToggleAttachmentSelection;
  final ValueChanged<String>? onReplyPreviewTap;
  final ValueChanged<ChatMessage>? onTogglePin;
  final void Function(ChatMessage message, bool deleteForEveryone)? onDelete;
  final Future<void> Function(ChatMessage message, String conversationId)?
  onForward;
  final void Function(ChatMessage message, String emoji)? onReaction;
  final String deleteForEveryoneName;
  final bool showTail;
  final bool showMetadata;
  final bool isSelecting;
  final Set<String> selectedAttachmentIds;

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> with TickerProviderStateMixin {
  static const Duration _deleteForMeDuration = Duration(milliseconds: 240);
  static const Duration _deleteForEveryoneDuration = Duration(
    milliseconds: 280,
  );
  static const double _replyThreshold = 64;
  static const double _maximumReplyDrag = 88;
  static const String _doubleTapReaction = '❤️';
  static const Duration _heartReactionDuration = Duration(milliseconds: 420);
  static const Duration _heartRemovalDuration = Duration(milliseconds: 260);

  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;
  LocalHistoryEntry? _overlayHistoryEntry;
  bool _removingOverlayHistory = false;

  late final AnimationController _overlayController;
  late final AnimationController _pressController;
  late final Listenable _bubbleMotion;
  Timer? _pressDelayTimer;
  double _openingBubbleScale = 1;

  late final AnimationController _heartReactionController;

  late final Animation<double> _backgroundAnimation;

  late final Animation<double> _popupAnimation;

  late final Animation<double> _fadeAnimation;

  late final Animation<double> _sourceBubbleAnimation;

  final GlobalKey _bubbleKey = GlobalKey();
  final GlobalKey _messageBodyKey = GlobalKey();

  double _bubbleShiftY = 0;
  double _actionMenuBottomInset = 0;
  double _connectorLeadingEdgeDistance = 30;

  bool _showFullEmojiPicker = false;
  bool _isDeletingForMe = false;
  bool _isAnimatingHeartReaction = false;
  bool _isRemovingHeartReaction = false;
  ChatMessage? _messageBeforeDelete;

  static const double _quickEmojiRowHeight = 56;
  static const double _preferredEmojiPickerHeight = 280;

  static const double _actionMenuItemHeight = 48;
  static const double _actionMenuHeaderHeight = 50;
  static const double _menuGap = 12;
  static const double _actionMenuGap = 12;

  static const Duration _pickerExpandDuration = Duration(milliseconds: 180);
  static const Duration _pickerCollapseDuration = Duration(milliseconds: 140);
  static const Curve _pickerMotionCurve = Curves.easeOutCubic;

  final GlobalKey _quickEmojiRowKey = GlobalKey();
  double? _quickEmojiRowWidth;

  double _emojiPickerHeight = _preferredEmojiPickerHeight;

  final ValueNotifier<double> _replyDragX = ValueNotifier(0);
  bool _isReplyDragging = false;
  bool _didTriggerReplyHaptic = false;

  bool get _canCopyMessage {
    if (widget.data.isDeleted) return false;

    if (widget.data.hasSticker || widget.data.hasLocation) return false;

    return !widget.data.attachments.any(
      (attachment) =>
          attachment.kind == AttachmentKind.VOICE ||
          attachment.kind == AttachmentKind.FILE,
    );
  }

  bool get _canEditMessage {
    final content = widget.data.content?.trim();
    return widget.isMine &&
        widget.onEdit != null &&
        !widget.data.isDeleted &&
        !widget.data.isAutomatic &&
        !widget.data.hasAttachments &&
        !widget.data.hasLocation &&
        content != null &&
        content.isNotEmpty;
  }

  bool get _isDeleted => widget.data.deletedAt != null;

  List<MessageAttachment> get _downloadableAttachments {
    if (widget.data.isDeleted) return const [];

    return widget.data.attachments
        .where(
          (attachment) =>
              attachment.hasContent &&
              (attachment.isImage ||
                  attachment.isVideo ||
                  attachment.kind == AttachmentKind.FILE),
        )
        .toList(growable: false);
  }

  String get _saveActionTitle {
    final attachments = _downloadableAttachments;
    if (attachments.length > 1) {
      if (attachments.every((attachment) => attachment.isImage)) {
        return LocaleKeys.saveImages.tr;
      }
      if (attachments.every((attachment) => attachment.isVideo)) {
        return LocaleKeys.saveVideos.tr;
      }
      if (attachments.every(
        (attachment) => attachment.kind == AttachmentKind.FILE,
      )) {
        return LocaleKeys.saveFiles.tr;
      }
      return LocaleKeys.saveAttachments.tr;
    }

    final attachment = attachments.first;
    if (attachment.isImage) return LocaleKeys.saveImage.tr;
    if (attachment.isVideo) return LocaleKeys.saveVideo.tr;
    return LocaleKeys.saveFile.tr;
  }

  @override
  void initState() {
    super.initState();

    _overlayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      reverseDuration: const Duration(milliseconds: 140),
    );
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _bubbleMotion = Listenable.merge([_pressController, _overlayController]);

    _heartReactionController = AnimationController(
      vsync: this,
      duration: _heartReactionDuration,
    );

    _backgroundAnimation = CurvedAnimation(
      parent: _overlayController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _popupAnimation = CurvedAnimation(
      parent: _overlayController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _overlayController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );

    _sourceBubbleAnimation = ReverseAnimation(_fadeAnimation);
  }

  @override
  void didUpdateWidget(covariant ChatBubble oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.data.isDeleted && widget.data.isDeleted) {
      _messageBeforeDelete = oldWidget.data;
    } else if (!widget.data.isDeleted) {
      _messageBeforeDelete = null;
    }
  }

  @override
  void dispose() {
    _pressDelayTimer?.cancel();
    _removingOverlayHistory = true;
    _overlayHistoryEntry?.remove();
    _overlayHistoryEntry = null;
    _overlayEntry?.remove();
    _overlayEntry = null;

    _overlayController.dispose();
    _pressController.dispose();
    _heartReactionController.dispose();
    _replyDragX.dispose();
    super.dispose();
  }

  void _handleDoubleTapReaction() {
    if (_isAnimatingHeartReaction) return;
    if (_isDeleted || widget.isSelecting || widget.onReaction == null) return;

    unawaited(HapticFeedback.lightImpact());
    unawaited(_playDoubleTapReaction());
  }

  Future<void> _playDoubleTapReaction() async {
    final isRemoving = widget.data.reactions.any(
      (reaction) =>
          reaction.userId == widget.currentUserId &&
          reaction.emoji == _doubleTapReaction,
    );
    if (isRemoving && widget.data.reactions.length > 1) {
      widget.onReaction?.call(widget.data, _doubleTapReaction);
      return;
    }

    _heartReactionController.duration = isRemoving
        ? _heartRemovalDuration
        : _heartReactionDuration;
    setState(() {
      _isAnimatingHeartReaction = true;
      _isRemovingHeartReaction = isRemoving;
    });
    await _heartReactionController.forward(from: 0);
    if (!mounted) return;

    if (!_isDeleted && !widget.isSelecting) {
      widget.onReaction?.call(widget.data, _doubleTapReaction);
    }
    setState(() {
      _isAnimatingHeartReaction = false;
      _isRemovingHeartReaction = false;
    });
  }

  void _toggleEmojiPicker() {
    final willExpand = !_showFullEmojiPicker;

    if (willExpand) {
      final renderBox =
          _quickEmojiRowKey.currentContext?.findRenderObject() as RenderBox?;

      _quickEmojiRowWidth = renderBox?.size.width;
    }

    _showFullEmojiPicker = willExpand;
    _calculateBubbleShift();

    _overlayEntry?.markNeedsBuild();
  }

  Widget _animateOverlayShift({
    required Widget Function(double animatedShiftY) builder,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _bubbleShiftY),
      duration: _overlayController.isDismissed
          ? Duration.zero
          : _showFullEmojiPicker
          ? _pickerExpandDuration
          : _pickerCollapseDuration,
      curve: _pickerMotionCurve,
      builder: (context, animatedShiftY, child) {
        return builder(animatedShiftY);
      },
    );
  }

  void _calculateBubbleShift() {
    final bubbleContext = _bubbleKey.currentContext;
    if (bubbleContext == null) {
      _bubbleShiftY = 0;
      return;
    }

    final bubbleBox = bubbleContext.findRenderObject() as RenderBox?;
    final messageBodyBox =
        _messageBodyKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;

    if (bubbleBox == null || overlayBox == null) {
      _bubbleShiftY = 0;
      return;
    }

    final bubblePosition = bubbleBox.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );

    final bubbleTop = bubblePosition.dy;
    final bubbleBottom = bubbleTop + bubbleBox.size.height;

    if (messageBodyBox != null) {
      final messageBodyPosition = messageBodyBox.localToGlobal(
        Offset.zero,
        ancestor: overlayBox,
      );
      final messageBodyBottom =
          messageBodyPosition.dy + messageBodyBox.size.height;
      _actionMenuBottomInset = bubbleBottom - messageBodyBottom;

      _connectorLeadingEdgeDistance = widget.isMine
          ? bubblePosition.dx + bubbleBox.size.width - messageBodyPosition.dx
          : messageBodyPosition.dx +
                messageBodyBox.size.width -
                bubblePosition.dx;
    } else {
      _actionMenuBottomInset = 0;
      _connectorLeadingEdgeDistance = 30;
    }

    // Read without subscribing: MediaQuery.of here would make this bubble
    // rebuild on every keyboard frame after its first long press.
    final mediaQuery =
        context.getInheritedWidgetOfExactType<MediaQuery>()?.data ??
        MediaQuery.of(context);

    const edgePadding = 12.0;
    const appBarSpacing = 20.0;

    final appBarBottom = mediaQuery.padding.top + kToolbarHeight;

    final menuSafeTop = appBarBottom + appBarSpacing;

    final obscuredBottom = math.max(
      mediaQuery.padding.bottom,
      mediaQuery.viewInsets.bottom,
    );
    final safeBottom = overlayBox.size.height - obscuredBottom - edgePadding;

    _emojiPickerHeight = _preferredEmojiPickerHeight;

    final fullMenuHeight = _quickEmojiRowHeight + _emojiPickerHeight;

    if (_showFullEmojiPicker) {
      final minimumShift = menuSafeTop + fullMenuHeight + _menuGap - bubbleTop;
      _bubbleShiftY = minimumShift > 0 ? minimumShift : 0;
      return;
    }

    final reactionRowTop = bubbleTop - _menuGap - _quickEmojiRowHeight;
    final canPin = widget.onTogglePin != null && !widget.data.isDeleted;
    final canDelete = widget.onDelete != null && !widget.data.isDeleted;
    final canSave = _downloadableAttachments.isNotEmpty;
    final actionMenuIconCount =
        2 +
        (_canEditMessage ? 1 : 0) +
        (_canCopyMessage ? 1 : 0) +
        (canSave ? 1 : 0) +
        (canPin ? 1 : 0) +
        (canDelete ? 1 : 0) +
        (widget.onSelect != null ? 1 : 0);
    final actionMenuHeight =
        _actionMenuHeaderHeight + (_actionMenuItemHeight * actionMenuIconCount);
    final actionMenuBottom =
        bubbleBottom -
        _actionMenuBottomInset +
        _actionMenuGap +
        actionMenuHeight;

    final shiftNeededForTop = menuSafeTop - reactionRowTop;
    final shiftNeededForBottom = safeBottom - actionMenuBottom;

    if (shiftNeededForBottom < 0) {
      _bubbleShiftY = shiftNeededForBottom;
    } else if (shiftNeededForTop > 0) {
      _bubbleShiftY = shiftNeededForTop;
    } else {
      _bubbleShiftY = 0;
    }
  }

  Future<void> _hideOverlay() async {
    if (_overlayEntry == null) return;

    _openingBubbleScale = 1;
    await _overlayController.reverse();

    _overlayEntry?.remove();
    _overlayEntry = null;
    _bubbleShiftY = 0;

    _showFullEmojiPicker = false;

    final historyEntry = _overlayHistoryEntry;
    if (historyEntry != null) {
      _overlayHistoryEntry = null;
      _removingOverlayHistory = true;
      historyEntry.remove();
      _removingOverlayHistory = false;
    }
  }

  Future<void> _confirmDelete() async {
    await _hideOverlay();
    if (!mounted) return;

    final result = await showChatDeleteMessageDialog(
      context,
      recipientName: widget.deleteForEveryoneName,
      allowDeleteForEveryone: widget.isMine,
    );

    if (!mounted || result == null) return;

    if (result.deleteForEveryone) {
      widget.onDelete?.call(widget.data, true);
      return;
    }

    setState(() => _isDeletingForMe = true);
    await Future<void>.delayed(_deleteForMeDuration);
    if (!mounted) return;
    widget.onDelete?.call(widget.data, false);
  }

  Future<void> _copyMessage() async {
    if (!_canCopyMessage) return;

    await _hideOverlay();
    if (!mounted) return;

    try {
      final mediaCount = await ChatMessageClipboardService.copy(widget.data);
      if (mounted) {
        _showMessage(
          mediaCount > 1
              ? LocaleKeys.mediaItemsCopied.trParams({'count': '$mediaCount'})
              : LocaleKeys.messageCopied.tr,
        );
      }
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('CHAT_CLIPBOARD: Copy message failed: $error');
        debugPrintStack(
          label: 'CHAT_CLIPBOARD: Copy message',
          stackTrace: stackTrace,
        );
      }

      if (mounted) _showMessage(LocaleKeys.couldNotCopyThisMessage.tr);
    }
  }

  Future<void> _saveAttachments() async {
    final attachments = _downloadableAttachments;
    if (attachments.isEmpty) return;

    await _hideOverlay();
    if (!mounted) return;

    var savedCount = 0;
    try {
      for (final attachment in attachments) {
        final result = await ChatAttachmentDownloadManager.instance
            .saveToDevice(attachment);
        if (!mounted) return;
        if (result == ChatSaveResult.cancelled) return;
        if (result == ChatSaveResult.permissionDenied) {
          _showMessage(LocaleKeys.photoLibraryPermissionRequired.tr);
          return;
        }
        savedCount++;
      }

      if (savedCount > 0) {
        _showMessage(LocaleKeys.savedToYourDevice.tr);
      }
    } catch (_) {
      if (mounted) _showMessage(LocaleKeys.couldNotSaveThisMedia.tr);
    }
  }

  Future<void> _forwardMessage() async {
    await _hideOverlay();
    if (!mounted) return;

    final selection = await showChatForwardMessageSheet(context);
    if (!mounted || selection == null || widget.onForward == null) return;

    try {
      for (final destination in selection.destinations) {
        await widget.onForward!(widget.data, destination.id);
      }
      if (mounted) {
        final destinations = selection.destinations;
        _showMessage(
          destinations.length == 1
              ? LocaleKeys.forwardedTo.trParams({
                  'name': destinations.single.name,
                })
              : 'Forwarded to ${destinations.length} chats',
        );
      }
    } catch (_) {
      if (mounted) _showMessage(LocaleKeys.couldNotForwardThisMessage.tr);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  double get _pressedScale =>
      1 - 0.02 * Curves.easeOutCubic.transform(_pressController.value);

  double get _displayBubbleScale {
    if (MediaQuery.disableAnimationsOf(context)) return 1;
    if (_overlayEntry == null) return _pressedScale;
    // Keep the source and preview aligned throughout their cross-fade.
    if (_overlayController.status == AnimationStatus.reverse) return 1;
    return _openingBubbleScale +
        (1 - _openingBubbleScale) * _popupAnimation.value;
  }

  void _startPress(LongPressDownDetails details) {
    if (_overlayEntry != null || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _pressDelayTimer?.cancel();
    _pressDelayTimer = Timer(const Duration(milliseconds: 150), () {
      _pressDelayTimer = null;
      if (mounted && _overlayEntry == null) {
        _pressController.forward();
      }
    });
  }

  void _cancelPress() {
    _pressDelayTimer?.cancel();
    _pressDelayTimer = null;
    _pressController.reset();
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;

    _pressDelayTimer?.cancel();
    _pressDelayTimer = null;
    _openingBubbleScale = _pressedScale;
    _pressController.reset();
    unawaited(HapticFeedback.lightImpact());
    _calculateBubbleShift();

    _overlayEntry = OverlayEntry(builder: _buildOverlay);

    Overlay.of(context).insert(_overlayEntry!);
    final route = ModalRoute.of(context);
    if (route != null) {
      final historyEntry = LocalHistoryEntry(
        onRemove: () {
          _overlayHistoryEntry = null;
          if (!_removingOverlayHistory) unawaited(_hideOverlay());
        },
      );
      _overlayHistoryEntry = historyEntry;
      route.addLocalHistoryEntry(historyEntry);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _overlayEntry == null) return;

      final rowBox =
          _quickEmojiRowKey.currentContext?.findRenderObject() as RenderBox?;
      final rowWidth = rowBox?.size.width;
      if (rowWidth == null ||
          (_quickEmojiRowWidth != null &&
              (rowWidth - _quickEmojiRowWidth!).abs() < 0.5)) {
        return;
      }

      _quickEmojiRowWidth = rowWidth;
      _overlayEntry?.markNeedsBuild();
    });
    _overlayController.forward(from: 0);
  }

  Widget _buildOverlay(BuildContext context) {
    final glassTint = Theme.of(
      context,
    ).colorScheme.primary.withValues(alpha: 0.3);
    final bubblePreview = IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: ChatBubbleContent(
            data: widget.data,
            isMine: widget.isMine,
            currentUserId: widget.currentUserId,
            showTail: widget.showTail,
            showMetadata: true,
          ),
        ),
      ),
    );

    return Stack(
      children: [
        _buildOverlayBackdrop(glassTint),

        _buildBubblePreview(bubblePreview),

        _buildEmojiOverlay(),

        if (!_showFullEmojiPicker) _buildActionOverlay(),
      ],
    );
  }

  Widget _buildOverlayBackdrop(Color glassTint) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: _hideOverlay,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _backgroundAnimation,
          builder: (context, child) {
            final progress = _backgroundAnimation.value.clamp(0.0, 1.0);
            final tint = ColoredBox(
              color: glassTint.withValues(alpha: glassTint.a * progress),
            );
            if (MediaQuery.disableAnimationsOf(context)) return tint;
            // Avoid a fullscreen opacity layer.
            return ClipRect(
              child: BackdropFilter(
                enabled: progress > 0,
                filter: ImageFilter.blur(
                  sigmaX: 4 * progress,
                  sigmaY: 4 * progress,
                ),
                child: tint,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBubblePreview(Widget bubblePreview) {
    return _animateOverlayShift(
      builder: (animatedShiftY) => AnimatedBuilder(
        animation: _overlayController,
        child: bubblePreview,
        builder: (context, child) {
          final backgroundValue = _backgroundAnimation.value;
          final fadeValue = _fadeAnimation.value;
          final bubbleScale = _displayBubbleScale;

          return CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: Alignment.topLeft,
            followerAnchor: Alignment.topLeft,
            offset: Offset(0, animatedShiftY * backgroundValue),
            child: Opacity(
              opacity: fadeValue.clamp(0, 1),
              child: Transform.scale(
                key: const ValueKey('long-press-bubble-bounce'),
                scale: bubbleScale,
                alignment: widget.isMine
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmojiOverlay() {
    return _animateOverlayShift(
      builder: (animatedShiftY) => AnimatedBuilder(
        animation: _overlayController,
        child: RepaintBoundary(
          child: EmojiMenu(
            pickerExpandDuration: _pickerExpandDuration,
            pickerCollapseDuration: _pickerCollapseDuration,
            pickerMotionCurve: _pickerMotionCurve,
            quickEmojiRowKey: _quickEmojiRowKey,
            hideOverlay: _hideOverlay,
            showFullEmojiPicker: _showFullEmojiPicker,
            toggleEmojiPicker: _toggleEmojiPicker,
            isMine: widget.isMine,
            connectorOnTop: false,
            connectorLeadingEdgeDistance: _connectorLeadingEdgeDistance,
            quickEmojiRowWidth: _quickEmojiRowWidth,
            emojiPickerHeight: _emojiPickerHeight,
            onEmojiSelected: (emoji) {
              widget.onReaction?.call(widget.data, emoji);
            },
          ),
        ),
        builder: (context, child) {
          final backgroundValue = _backgroundAnimation.value;
          final popupValue = _popupAnimation.value;
          final fadeValue = _fadeAnimation.value;

          return CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: widget.isMine
                ? Alignment.topRight
                : Alignment.topLeft,
            followerAnchor: widget.isMine
                ? Alignment.bottomRight
                : Alignment.bottomLeft,
            offset: Offset(
              0,
              (animatedShiftY * backgroundValue) -
                  _menuGap +
                  ((1 - fadeValue) * 8),
            ),
            child: Opacity(
              opacity: fadeValue.clamp(0, 1),
              child: Transform.scale(
                scale: 0.85 + (0.15 * popupValue),
                alignment: widget.isMine
                    ? Alignment.bottomRight
                    : Alignment.bottomLeft,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionOverlay() {
    return _animateOverlayShift(
      builder: (animatedShiftY) => AnimatedBuilder(
        animation: _overlayController,
        child: RepaintBoundary(
          child: ActionMenu(
            isPinned: widget.data.isPinned,
            onSelect: widget.onSelect == null
                ? null
                : () async {
                    await _hideOverlay();
                    if (mounted) widget.onSelect?.call(widget.data);
                  },
            onReply: widget.onReply == null
                ? null
                : () {
                    _hideOverlay();
                    widget.onReply?.call(widget.data);
                  },
            onEdit: !_canEditMessage
                ? null
                : () {
                    _hideOverlay();
                    widget.onEdit?.call(widget.data);
                  },
            onCopy: _canCopyMessage ? _copyMessage : null,
            onSave: _downloadableAttachments.isEmpty ? null : _saveAttachments,
            saveTitle: _downloadableAttachments.isEmpty
                ? null
                : _saveActionTitle,
            onForward: widget.data.isDeleted || widget.onForward == null
                ? null
                : _forwardMessage,
            onTogglePin: widget.onTogglePin == null || widget.data.isDeleted
                ? null
                : () {
                    _hideOverlay();
                    widget.onTogglePin?.call(widget.data);
                  },
            onDelete: widget.onDelete != null && !widget.data.isDeleted
                ? _confirmDelete
                : null,
          ),
        ),
        builder: (context, child) {
          final backgroundValue = _backgroundAnimation.value;
          final popupValue = _popupAnimation.value;
          final fadeValue = _fadeAnimation.value;

          return CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: widget.isMine
                ? Alignment.bottomRight
                : Alignment.bottomLeft,
            followerAnchor: widget.isMine
                ? Alignment.topRight
                : Alignment.topLeft,
            offset: Offset(
              widget.isMine ? -8 : 8,
              (animatedShiftY * backgroundValue) +
                  _actionMenuGap -
                  _actionMenuBottomInset +
                  ((1 - fadeValue) * 8),
            ),
            child: Opacity(
              opacity: fadeValue.clamp(0, 1),
              child: Transform.scale(
                scale: 0.85 + (0.15 * popupValue),
                alignment: widget.isMine
                    ? Alignment.topRight
                    : Alignment.topLeft,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  void _onReplyDragStart(DragStartDetails details) {
    _isReplyDragging = true;
    _didTriggerReplyHaptic = false;
  }

  void _onReplyDragUpdate(DragUpdateDetails details) {
    final nextOffset = widget.isMine
        ? (_replyDragX.value + details.delta.dx).clamp(-_maximumReplyDrag, 0.0)
        : (_replyDragX.value + details.delta.dx).clamp(0.0, _maximumReplyDrag);

    // Drives only the drag transform; avoids rebuilding the bubble per frame.
    _replyDragX.value = nextOffset;

    if (nextOffset.abs() >= _replyThreshold && !_didTriggerReplyHaptic) {
      _didTriggerReplyHaptic = true;
      unawaited(HapticFeedback.selectionClick());
    } else if (nextOffset.abs() < _replyThreshold) {
      _didTriggerReplyHaptic = false;
    }
  }

  void _onReplyDragEnd(DragEndDetails details) {
    final shouldReply = _replyDragX.value.abs() >= _replyThreshold;

    _resetReplyDrag();

    if (shouldReply) widget.onReply?.call(widget.data);
  }

  void _onReplyDragCancel() => _resetReplyDrag();

  void _resetReplyDrag() {
    _isReplyDragging = false;
    _didTriggerReplyHaptic = false;
    _replyDragX.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final activeMessage = widget.data.isDeleted
        ? _messageBeforeDelete ?? widget.data
        : widget.data;

    final bubble = GestureDetector(
      key: const ValueKey('chat-bubble-double-tap-area'),
      behavior: HitTestBehavior.opaque,
      onDoubleTap: _isDeleted || widget.isSelecting || widget.onReaction == null
          ? null
          : _handleDoubleTapReaction,
      child: Align(
        alignment: widget.isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Stack(
          alignment: widget.isMine
              ? Alignment.centerRight
              : Alignment.centerLeft,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: widget.isMine ? null : 13,
              right: widget.isMine ? 13 : null,
              child: ValueListenableBuilder<double>(
                valueListenable: _replyDragX,
                child: Transform.flip(
                  flipX: !widget.isMine,
                  child: Icon(
                    Icons.reply_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                builder: (context, dragX, child) {
                  final replyProgress = (dragX.abs() / _replyThreshold).clamp(
                    0.0,
                    1.0,
                  );
                  return Opacity(
                    opacity: replyProgress,
                    child: Transform.scale(
                      scale: 0.72 + (replyProgress * 0.28),
                      child: child,
                    ),
                  );
                },
              ),
            ),
            ValueListenableBuilder<double>(
              valueListenable: _replyDragX,
              builder: (context, dragX, child) => AnimatedContainer(
                duration: _isReplyDragging
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(dragX, 0, 0),
                child: child,
              ),
              child: CompositedTransformTarget(
                key: _bubbleKey,
                link: _layerLink,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onLongPress: _isDeleted || widget.isSelecting
                      ? null
                      : _showOverlay,
                  onLongPressDown: _isDeleted || widget.isSelecting
                      ? null
                      : _startPress,
                  onLongPressCancel: _cancelPress,
                  onLongPressEnd: (_) => _cancelPress(),
                  onHorizontalDragStart:
                      widget.onReply == null || widget.isSelecting
                      ? null
                      : _onReplyDragStart,
                  onHorizontalDragUpdate:
                      widget.onReply == null || widget.isSelecting
                      ? null
                      : _onReplyDragUpdate,
                  onHorizontalDragEnd:
                      widget.onReply == null || widget.isSelecting
                      ? null
                      : _onReplyDragEnd,
                  onHorizontalDragCancel:
                      widget.onReply == null || widget.isSelecting
                      ? null
                      : _onReplyDragCancel,
                  child: AnimatedBuilder(
                    animation: _bubbleMotion,
                    builder: (context, child) => Transform.scale(
                      key: const ValueKey('chat-bubble-press-scale'),
                      scale: _displayBubbleScale,
                      alignment: widget.isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: child,
                    ),
                    child: FadeTransition(
                      opacity: _sourceBubbleAnimation,
                      child: AnimatedCrossFade(
                        key: const ValueKey('delete-for-everyone-cross-fade'),
                        firstChild: ChatBubbleContent(
                          data:
                              _isAnimatingHeartReaction &&
                                  !_isRemovingHeartReaction
                              ? activeMessage.copyWith(
                                  reactions: [
                                    ...activeMessage.reactions.where(
                                      (r) => r.userId != widget.currentUserId,
                                    ),
                                    MessageReaction(
                                      id: 'heart-preview',
                                      userId: widget.currentUserId,
                                      emoji: _doubleTapReaction,
                                      createdAt: widget.data.createdAt,
                                    ),
                                  ],
                                )
                              : activeMessage,
                          isMine: widget.isMine,
                          currentUserId: widget.currentUserId,
                          showTail: widget.showTail,
                          showMetadata: widget.showMetadata,
                          isSelecting: widget.isSelecting,
                          selectedAttachmentIds: widget.selectedAttachmentIds,
                          onToggleAttachmentSelection:
                              widget.onToggleAttachmentSelection,
                          hideReactions:
                              _isDeletingForMe || widget.data.isDeleted,
                          concealReactions: _isAnimatingHeartReaction,
                          animateReactionRemoval: _isRemovingHeartReaction,
                          reactionAnimation: _heartReactionController,
                          messageBodyKey: _messageBodyKey,
                          onReplyPreviewTap: widget.onReplyPreviewTap,
                        ),
                        // The hidden child is still built and laid out, so
                        // only build the deleted bubble once it is needed.
                        secondChild: widget.data.isDeleted
                            ? ChatBubbleContent(
                                data: widget.data,
                                isMine: widget.isMine,
                                currentUserId: widget.currentUserId,
                                showTail: widget.showTail,
                                showMetadata: widget.showMetadata,
                                hideReactions: true,
                                onReplyPreviewTap: widget.onReplyPreviewTap,
                              )
                            : const SizedBox.shrink(),
                        crossFadeState: widget.data.isDeleted
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: widget.data.isDeleted
                            ? _deleteForEveryoneDuration
                            : const Duration(milliseconds: 1),
                        firstCurve: const Interval(
                          0,
                          0.65,
                          curve: Curves.easeIn,
                        ),
                        secondCurve: const Interval(
                          0.25,
                          1,
                          curve: Curves.easeOut,
                        ),
                        sizeCurve: Curves.easeInOutCubic,
                        alignment: widget.isMine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return TweenAnimationBuilder<double>(
      key: const ValueKey('delete-for-me-transition'),
      tween: Tween<double>(end: _isDeletingForMe ? 1 : 0),
      duration: _deleteForMeDuration,
      curve: Curves.linear,
      child: bubble,
      builder: (context, progress, child) {
        final easedProgress = Curves.easeInCubic.transform(progress);
        final horizontalTravel = (widget.isMine ? 14.0 : -14.0) * easedProgress;

        return IgnorePointer(
          ignoring: _isDeletingForMe,
          child: ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1 - easedProgress,
              child: Opacity(
                key: const ValueKey('delete-for-me-opacity'),
                opacity: 1 - easedProgress,
                child: Transform.translate(
                  offset: Offset(horizontalTravel, 0),
                  child: Transform.scale(
                    scale: 1 - (0.04 * easedProgress),
                    alignment: widget.isMine
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

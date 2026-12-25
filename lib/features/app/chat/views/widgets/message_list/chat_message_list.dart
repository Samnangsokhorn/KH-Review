import 'package:flutter/foundation.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/conversation.dart';
import 'package:travel_project/features/app/chat/view_models/chat_voice_playback_controller.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/chat_bubble.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/adaptive_chat_composer_backdrop.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_pinned_messages_sheet.dart';
import 'package:travel_project/features/app/chat/views/widgets/message_list/chat_shimmer_loading_widget.dart';
import 'package:travel_project/features/auth/auth.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/utils/extension/duration_extension.dart';
import 'package:travel_project/core/utils/responsive_utils.dart';

class ChatMessageList extends StatefulWidget {
  const ChatMessageList({
    super.key,
    required this.conversation,
    required this.currentUserId,
    required this.messages,
    required this.pinnedMessages,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.onEnsureMessageLoaded,
    required this.onReply,
    required this.onEdit,
    required this.onTogglePin,
    required this.onUnpinAll,
    required this.onDelete,
    required this.onForward,
    required this.onReaction,
    required this.deleteForEveryoneName,
    this.isSelecting = false,
    this.selectedMessageIds = const {},
    this.selectedAttachmentIdsByMessage = const {},
    this.onSelect,
    this.onToggleAttachmentSelection,
    this.bottomContentInset = 16,
    this.bottomContentInsetListenable,
  });

  final bool isSelecting;
  final Set<String> selectedMessageIds;
  final Map<String, Set<String>> selectedAttachmentIdsByMessage;
  final ValueChanged<ChatMessage>? onSelect;
  final void Function(ChatMessage, MessageAttachment)?
  onToggleAttachmentSelection;
  final Conversation conversation;
  final String currentUserId;
  final List<ChatMessage> messages;
  final List<ChatMessage> pinnedMessages;
  final bool hasMore;
  final bool isLoadingMore;
  final Future<void> Function() onLoadMore;
  final Future<bool> Function(String messageId) onEnsureMessageLoaded;
  final ValueChanged<ChatMessage> onReply;
  final ValueChanged<ChatMessage> onEdit;
  final ValueChanged<ChatMessage> onTogglePin;
  final VoidCallback onUnpinAll;
  final void Function(ChatMessage message, bool deleteForEveryone) onDelete;
  final Future<void> Function(ChatMessage message, String conversationId)
  onForward;
  final void Function(ChatMessage message, String emoji) onReaction;
  final String deleteForEveryoneName;
  final double bottomContentInset;
  final ValueListenable<double>? bottomContentInsetListenable;

  @override
  State<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends State<ChatMessageList> {
  static const double _topBannerRowExtent = 56;
  static const double _topBannerProgressExtent = 2;
  static const Duration _messageGroupWindow = Duration(minutes: 5);

  final Set<String> _pendingOutgoingEntryAnimations = {};
  final AutoScrollController _scrollController = AutoScrollController(
    axis: Axis.vertical,
  );

  // Scroll-driven UI state lives in notifiers: a setState here would rebuild
  // every visible bubble because SliverChildBuilderDelegate always rebuilds.
  final ValueNotifier<DateTime?> _floatingDate = ValueNotifier(null);
  final ValueNotifier<bool> _showFloatingDate = ValueNotifier(false);
  final ValueNotifier<bool> _showScrollToBottom = ValueNotifier(false);
  late final Listenable _floatingDateListenable = Listenable.merge([
    _floatingDate,
    _showFloatingDate,
  ]);

  Timer? _hideTimer;
  bool _isNavigatingToReply = false;
  bool _isHandlingPinnedTap = false;
  bool _floatingDateUpdateScheduled = false;
  int _currentPinnedIndex = 0;
  Map<String, int> _messageIndexByClientId = const {};

  // Reusing an identical ChatBubble instance lets Flutter skip rebuilding
  // unchanged rows when the list rebuilds (reactions, pins, selection...).
  final Map<String, ChatBubble> _bubbleCache = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreNearOlderEdge);
    _scrollController.addListener(_handleScrollPosition);
    _scheduleLoadMoreCheck();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bubbleCache.clear();
  }

  @override
  void didUpdateWidget(covariant ChatMessageList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentUserId != widget.currentUserId ||
        oldWidget.isSelecting != widget.isSelecting ||
        oldWidget.deleteForEveryoneName != widget.deleteForEveryoneName ||
        oldWidget.onSelect != widget.onSelect ||
        oldWidget.onToggleAttachmentSelection !=
            widget.onToggleAttachmentSelection ||
        oldWidget.onReply != widget.onReply ||
        oldWidget.onEdit != widget.onEdit ||
        oldWidget.onTogglePin != widget.onTogglePin ||
        oldWidget.onDelete != widget.onDelete ||
        oldWidget.onForward != widget.onForward ||
        oldWidget.onReaction != widget.onReaction) {
      _bubbleCache.clear();
    }

    final previousPinnedMessage = oldWidget.pinnedMessages.isEmpty
        ? null
        : oldWidget.pinnedMessages[_currentPinnedIndex <
                  oldWidget.pinnedMessages.length
              ? _currentPinnedIndex
              : oldWidget.pinnedMessages.length - 1];
    if (widget.pinnedMessages.isEmpty) {
      _currentPinnedIndex = 0;
    } else {
      final preservedIndex = previousPinnedMessage == null
          ? -1
          : widget.pinnedMessages.indexWhere(
              (message) => message.id == previousPinnedMessage.id,
            );
      _currentPinnedIndex = preservedIndex >= 0
          ? preservedIndex
          : _currentPinnedIndex < widget.pinnedMessages.length
          ? _currentPinnedIndex
          : widget.pinnedMessages.length - 1;
    }

    final newestMessage = widget.messages.firstOrNull;
    final insertedOutgoingMessage =
        newestMessage != null &&
        !oldWidget.messages.any(
          (message) => message.clientMessageId == newestMessage.clientMessageId,
        ) &&
        newestMessage.senderId == widget.currentUserId;

    if (insertedOutgoingMessage) {
      _pendingOutgoingEntryAnimations.add(newestMessage.clientMessageId);
    }

    _scheduleFloatingDateUpdate();
    _scheduleLoadMoreCheck();

    if (insertedOutgoingMessage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_scrollToBottom());
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _scrollController
      ..removeListener(_loadMoreNearOlderEdge)
      ..dispose();
    _floatingDate.dispose();
    _showFloatingDate.dispose();
    _showScrollToBottom.dispose();
    super.dispose();
  }

  void _loadMoreNearOlderEdge() {
    if (!_scrollController.hasClients ||
        !widget.hasMore ||
        widget.isLoadingMore) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      unawaited(widget.onLoadMore());
    }
  }

  void _handleScrollPosition() {
    if (!_scrollController.hasClients) return;

    _scheduleFloatingDateUpdate();

    final position = _scrollController.position;

    _showScrollToBottom.value =
        position.pixels > position.minScrollExtent + 120;
  }

  Future<void> _scrollToBottom() async {
    if (!_scrollController.hasClients) return;

    await _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _scheduleLoadMoreCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMoreNearOlderEdge();
    });
  }

  Future<void> _scrollToMessage(String messageId) async {
    if (_isNavigatingToReply) return;

    _isNavigatingToReply = true;
    try {
      var targetIndex = _messageIndex(messageId);

      if (targetIndex == -1) {
        final wasLoaded = await widget.onEnsureMessageLoaded(messageId);
        if (!wasLoaded || !mounted) return;
        await WidgetsBinding.instance.endOfFrame;
        targetIndex = _messageIndex(messageId);
      }

      if (!mounted || targetIndex == -1) return;

      await _scrollController.scrollToIndex(
        targetIndex,
        duration: const Duration(milliseconds: 520),
        preferPosition: AutoScrollPosition.middle,
      );

      if (!mounted) return;
      await _scrollController.highlight(
        targetIndex,
        highlightDuration: const Duration(milliseconds: 850),
      );
    } finally {
      _isNavigatingToReply = false;
    }
  }

  Future<void> _showPinnedMessages() async {
    final result = await showChatPinnedMessagesSheet(
      context,
      messages: widget.pinnedMessages,
      currentUserId: widget.currentUserId,
    );
    if (!mounted || result == null) return;

    if (result.unpinAll) {
      widget.onUnpinAll();
    } else if (result.messageId case final messageId?) {
      await _scrollToMessage(messageId);
    }
  }

  Future<void> _handlePinnedTap() async {
    if (_isHandlingPinnedTap || widget.pinnedMessages.isEmpty) return;

    _isHandlingPinnedTap = true;
    try {
      final pinnedMessage = widget.pinnedMessages[_currentPinnedIndex];
      await _scrollToMessage(pinnedMessage.id);

      if (!mounted || widget.pinnedMessages.length <= 1) return;

      final tappedIndex = widget.pinnedMessages.indexWhere(
        (message) => message.id == pinnedMessage.id,
      );
      if (tappedIndex == -1) return;

      setState(() {
        _currentPinnedIndex = (tappedIndex + 1) % widget.pinnedMessages.length;
      });
    } finally {
      _isHandlingPinnedTap = false;
    }
  }

  int _messageIndex(String messageId) {
    return widget.messages.indexWhere(
      (message) =>
          message.id == messageId || message.clientMessageId == messageId,
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _hideTimer?.cancel();
    } else if (notification is ScrollUpdateNotification ||
        notification is OverscrollNotification) {
      _hideTimer?.cancel();
      _showFloatingDate.value = true;
    } else if (notification is ScrollEndNotification) {
      _hideTimer?.cancel();
      _hideTimer = Timer(const Duration(milliseconds: 650), () {
        if (mounted) _showFloatingDate.value = false;
      });
    }

    return false;
  }

  void _scheduleFloatingDateUpdate() {
    if (_floatingDateUpdateScheduled) return;

    _floatingDateUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _floatingDateUpdateScheduled = false;
      if (mounted) _updateFloatingDate();
    });
  }

  void _updateFloatingDate() {
    final topMessageDate = _dateAtFloatingHeader();

    if (topMessageDate != null &&
        !_isSameDay(topMessageDate, _floatingDate.value)) {
      _floatingDate.value = topMessageDate;
    }
  }

  DateTime? _dateAtFloatingHeader() {
    final listeningMessage = ChatVoicePlaybackController.find.currentMessage;
    final bannerRowCount =
        (listeningMessage == null ? 0 : 1) +
        (widget.pinnedMessages.isEmpty ? 0 : 1);
    final bannerExtent =
        (bannerRowCount * _topBannerRowExtent) +
        (bannerRowCount > 1 ? _topBannerProgressExtent : 0);
    final headerY = MediaQuery.paddingOf(context).top + 8 + bannerExtent;

    ChatMessage? closestMessageBelowHeader;
    var closestTopBelowHeader = double.infinity;

    // AutoScrollTag registers only mounted rows, including the scroll cache.
    // Do not scan the entire loaded history on every scroll frame.
    for (final MapEntry(key: index, value: tag)
        in _scrollController.tagMap.entries) {
      if (index < 0 || index >= widget.messages.length || !tag.mounted) {
        continue;
      }
      final message = widget.messages[index];
      final renderObject = tag.context.findRenderObject();
      if (renderObject is! RenderBox ||
          !renderObject.attached ||
          !renderObject.hasSize) {
        continue;
      }

      final itemTop = renderObject.localToGlobal(Offset.zero).dy;
      final itemBottom = itemTop + renderObject.size.height;

      if (itemTop <= headerY && itemBottom > headerY) {
        return message.createdAt.toLocal();
      }

      if (itemTop > headerY && itemTop < closestTopBelowHeader) {
        closestTopBelowHeader = itemTop;
        closestMessageBelowHeader = message;
      }
    }

    return closestMessageBelowHeader?.createdAt.toLocal();
  }

  @override
  Widget build(BuildContext context) {
    final playbackController = ChatVoicePlaybackController.find;

    return Obx(() {
      final listeningMessage = playbackController.currentMessage;
      return _buildMessageStack(
        context,
        playbackController: playbackController,
        listeningMessage: listeningMessage,
      );
    });
  }

  Widget _buildMessageStack(
    BuildContext context, {
    required ChatVoicePlaybackController playbackController,
    required ChatMessage? listeningMessage,
  }) {
    final pinnedMessage = widget.pinnedMessages.isEmpty
        ? null
        : widget.pinnedMessages[_currentPinnedIndex];
    final appBarBottom = MediaQuery.paddingOf(context).top;
    final topBannerRowCount =
        (listeningMessage == null ? 0 : 1) + (pinnedMessage == null ? 0 : 1);
    final topBannerExtent =
        (topBannerRowCount * _topBannerRowExtent) +
        (topBannerRowCount > 1 ? _topBannerProgressExtent : 0);
    final topContentInset = appBarBottom + 20 + topBannerExtent;
    final showHistoryProfile = !widget.hasMore;
    final trailingItemCount = widget.isLoadingMore || showHistoryProfile
        ? 1
        : 0;

    _messageIndexByClientId = {
      for (var i = 0; i < widget.messages.length; i++)
        widget.messages[i].clientMessageId: i,
    };
    _bubbleCache.removeWhere(
      (id, _) => !_messageIndexByClientId.containsKey(id),
    );

    final messageSliver = SliverList.separated(
      itemCount: widget.messages.length + trailingItemCount,
      // Lets rows keep their element/state when a new message shifts indices,
      // instead of rebuilding every visible bubble from scratch.
      findItemIndexCallback: (key) =>
          key is ValueKey<String> ? _messageIndexByClientId[key.value] : null,
      separatorBuilder: (_, index) {
        if (index >= widget.messages.length - 1) {
          return const Gap(10);
        }

        final message = widget.messages[index];
        final adjacentMessage = widget.messages[index + 1];
        if (message.hasLocation || adjacentMessage.hasLocation) {
          return const Gap(8);
        }

        return Gap(_belongsToSameGroup(message, adjacentMessage) ? 3 : 10);
      },
      itemBuilder: (context, index) => _buildMessageItem(index),
    );

    final bottomInset = widget.bottomContentInsetListenable;

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _handleScrollNotification,
          child: ChatBackdropGroup(
            child: CustomScrollView(
              controller: _scrollController,
              reverse: true,
              slivers: [
                if (bottomInset == null)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      0,
                      topContentInset,
                      0,
                      widget.bottomContentInset,
                    ),
                    sliver: messageSliver,
                  )
                else
                  ValueListenableBuilder<double>(
                    valueListenable: bottomInset,
                    child: messageSliver,
                    builder: (context, value, child) => SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        0,
                        topContentInset,
                        0,
                        value,
                      ),
                      sliver: child,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (listeningMessage != null || pinnedMessage != null)
          Positioned(
            top: appBarBottom + 4,
            left: 8,
            right: 8,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  key: const ValueKey('combined-chat-banner-backdrop'),
                  top: -4,
                  bottom: 8,
                  left: -8,
                  right: -8,
                  child: Transform.flip(
                    flipY: true,
                    child: const AdaptiveChatComposerBackdrop(),
                  ),
                ),
                _CombinedChatBanner(
                  listeningMessage: listeningMessage,
                  conversation: widget.conversation,
                  pinnedMessage: pinnedMessage,
                  playbackController: playbackController,
                  onListeningTap: listeningMessage == null
                      ? null
                      : () => _scrollToMessage(listeningMessage.id),
                  onPinnedTap: pinnedMessage == null ? null : _handlePinnedTap,
                  pinnedCount: widget.pinnedMessages.length,
                  onPinnedPreview: pinnedMessage == null
                      ? null
                      : _showPinnedMessages,
                ),
              ],
            ),
          ),
        Positioned(
          top: appBarBottom + 8 + topBannerExtent,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: _floatingDateListenable,
              builder: (context, _) {
                final floatingDate = _floatingDate.value;
                return AnimatedOpacity(
                  opacity: _showFloatingDate.value && floatingDate != null
                      ? 1
                      : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Center(child: _ChatDatePill(date: floatingDate)),
                );
              },
            ),
          ),
        ),

        ValueListenableBuilder<double>(
          valueListenable:
              bottomInset ?? AlwaysStoppedAnimation(widget.bottomContentInset),
          builder: (context, value, child) => Positioned(
            right: ChatLayout.scrollToBottomRightInset(context),
            bottom: value + ChatLayout.scrollToBottomBottomInset(context),
            child: child!,
          ),
          child: _ScrollToBottomVisibility(
            showListenable: _showScrollToBottom,
            child: SizedBox(
              width: ChatLayout.scrollToBottomSize(context),
              height: ChatLayout.scrollToBottomSize(context),
              child: ChatBlurryBackground(
                blurSigma: 2,
                borderRadius: .circular(999),
                reduceOnLowEndDevices: true,
                reducedTint: Theme.of(
                  context,
                ).cardColor.withValues(alpha: 0.25),
                child: FloatingActionButton.small(
                  heroTag: 'chat-scroll-bottom',
                  elevation: 1,
                  highlightElevation: 2,
                  hoverElevation: 5,
                  focusElevation: 5,
                  backgroundColor: Theme.of(
                    context,
                  ).cardColor.withValues(alpha: 0.7),
                  onPressed: _scrollToBottom,
                  child: SvgWidget(
                    svg: AssetSVG.arrowDown,
                    width: ChatLayout.scrollToBottomIconSize(context),
                    height: ChatLayout.scrollToBottomIconSize(context),
                    color: Theme.of(context).textTheme.displayMedium?.color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageItem(int index) {
    if (index == widget.messages.length) {
      return widget.isLoadingMore
          ? const _OlderMessagesLoader()
          : _ChatHistoryProfileCard(conversation: widget.conversation);
    }

    final message = widget.messages[index];
    final showDateSeparator = _showsDateSeparatorAt(index);
    final newerMessage = index > 0 ? widget.messages[index - 1] : null;
    final showTail =
        newerMessage == null || !_belongsToSameGroup(message, newerMessage);
    final showMetadata =
        newerMessage == null ||
        message.senderId != newerMessage.senderId ||
        !_isSameMinute(
          _messageMetadataTime(message),
          _messageMetadataTime(newerMessage),
        );

    return Column(
      key: ValueKey<String>(message.clientMessageId),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDateSeparator)
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: _ChatDatePill(
              date: message.createdAt.toLocal(),
              grouped: true,
            ),
          ),
        if (message.isAutomatic)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: AppText(
              text: LocaleKeys.autoMessgae.tr,
              textAlign: TextAlign.center,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        AutoScrollTag(
          key: ValueKey('scroll-${message.clientMessageId}'),
          controller: _scrollController,
          index: index,
          highlightColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.16),
          child: _SentMessageEntryAnimation(
            key: ValueKey('entry-${message.clientMessageId}'),
            animate: _pendingOutgoingEntryAnimations.contains(
              message.clientMessageId,
            ),
            onAnimationStarted: () {
              _pendingOutgoingEntryAnimations.remove(message.clientMessageId);
            },
            child: _selectionRow(
              message,
              _bubbleFor(
                message,
                showTail: showTail && !message.isAutomatic,
                showMetadata: showMetadata && !message.isAutomatic,
              ),
            ),
          ),
        ),
      ],
    );
  }

  ChatBubble _bubbleFor(
    ChatMessage message, {
    required bool showTail,
    required bool showMetadata,
  }) {
    final selectedAttachmentIds =
        widget.selectedAttachmentIdsByMessage[message.clientMessageId] ??
        const <String>{};
    final cached = _bubbleCache[message.clientMessageId];
    if (cached != null &&
        identical(cached.data, message) &&
        cached.showTail == showTail &&
        cached.showMetadata == showMetadata &&
        setEquals(cached.selectedAttachmentIds, selectedAttachmentIds)) {
      return cached;
    }

    return _bubbleCache[message.clientMessageId] = ChatBubble(
      key: ValueKey(message.clientMessageId),
      data: message,
      isMine: message.senderId == widget.currentUserId,
      currentUserId: widget.currentUserId,
      showTail: showTail,
      showMetadata: showMetadata,
      isSelecting: widget.isSelecting,
      selectedAttachmentIds: selectedAttachmentIds,
      onSelect: widget.onSelect,
      onToggleAttachmentSelection: widget.onToggleAttachmentSelection,
      onReply: widget.onReply,
      onEdit: widget.onEdit,
      onReplyPreviewTap: _scrollToMessage,
      onTogglePin: widget.onTogglePin,
      onDelete: widget.onDelete,
      onForward: widget.onForward,
      onReaction: widget.onReaction,
      deleteForEveryoneName: widget.deleteForEveryoneName,
    );
  }

  Widget _selectionRow(ChatMessage message, Widget bubble) {
    if (!widget.isSelecting) return bubble;
    final individuallySelectable =
        message.attachments
            .where((attachment) => attachment.isMedia && attachment.hasContent)
            .length >
        1;
    final selected = individuallySelectable
        ? (widget
                  .selectedAttachmentIdsByMessage[message.clientMessageId]
                  ?.isNotEmpty ??
              false)
        : widget.selectedMessageIds.contains(message.clientMessageId);
    final enabled = !message.isDeleted;
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      selected: selected,
      label: 'Select message',
      child: GestureDetector(
        key: ValueKey('select-message-${message.clientMessageId}'),
        behavior: HitTestBehavior.opaque,
        onTap: enabled && !individuallySelectable
            ? () => widget.onSelect?.call(message)
            : null,
        child: ColoredBox(
          color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
          child: Row(
            children: [
              SizedBox(
                width: 38,
                child: enabled && !individuallySelectable
                    ? Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: selected
                            ? color
                            : Theme.of(context).colorScheme.outline,
                        size: 23,
                      )
                    : null,
              ),
              Expanded(
                child: IgnorePointer(
                  ignoring: !individuallySelectable,
                  child: bubble,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _showsDateSeparatorAt(int index) {
    final nextOlderIndex = index + 1;
    if (nextOlderIndex >= widget.messages.length) {
      return !widget.hasMore;
    }

    return !_isSameDay(
      widget.messages[index].createdAt.toLocal(),
      widget.messages[nextOlderIndex].createdAt.toLocal(),
    );
  }

  bool _belongsToSameGroup(ChatMessage first, ChatMessage second) {
    if (first.senderId != second.senderId) return false;

    final firstDate = first.createdAt.toLocal();
    final secondDate = second.createdAt.toLocal();
    if (!_isSameDay(firstDate, secondDate)) return false;

    return firstDate.difference(secondDate).abs() <= _messageGroupWindow;
  }
}

DateTime _messageMetadataTime(ChatMessage message) {
  return (message.deletedAt ?? message.editedAt ?? message.createdAt).toLocal();
}

bool _isSameMinute(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day &&
      first.hour == second.hour &&
      first.minute == second.minute;
}

class _CombinedChatBanner extends StatelessWidget {
  const _CombinedChatBanner({
    required this.listeningMessage,
    required this.conversation,
    required this.pinnedMessage,
    required this.pinnedCount,
    required this.playbackController,
    required this.onListeningTap,
    required this.onPinnedTap,
    required this.onPinnedPreview,
  });

  final ChatMessage? listeningMessage;
  final Conversation conversation;
  final ChatMessage? pinnedMessage;
  final int pinnedCount;
  final ChatVoicePlaybackController playbackController;
  final VoidCallback? onListeningTap;
  final VoidCallback? onPinnedTap;
  final VoidCallback? onPinnedPreview;

  @override
  Widget build(BuildContext context) {
    final hasStackedBanners = listeningMessage != null && pinnedMessage != null;
    const transitionDuration = Duration(milliseconds: 220);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: hasStackedBanners ? 16 : 20),
      duration: transitionDuration,
      curve: Curves.easeOutCubic,
      builder: (context, radius, _) {
        final borderRadius = BorderRadius.circular(radius);

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 14,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AnimatedSize(
            duration: transitionDuration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: ChatBlurryBackground(
              borderRadius: borderRadius,
              reduceOnLowEndDevices: true,
              reducedTint: Theme.of(context).cardColor.withValues(alpha: 0.2),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withValues(alpha: 0.72),
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: Theme.brightnessOf(context) == .dark
                        ? AppColors.white.withValues(alpha: 0.1)
                        : const Color(0xFFF2F9FF).withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  type: MaterialType.transparency,
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: transitionDuration,
                          reverseDuration: transitionDuration,
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            return SizeTransition(
                              axis: Axis.vertical,
                              alignment: Alignment.topCenter,
                              sizeFactor: animation,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                          layoutBuilder: (currentChild, previousChildren) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: listeningMessage != null
                              ? Column(
                                  key: const ValueKey(
                                    'visible-listening-voice-banner',
                                  ),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _ListeningVoiceBanner(
                                      message: listeningMessage!,
                                      conversation: conversation,
                                      controller: playbackController,
                                      onTap: onListeningTap!,
                                    ),
                                    if (pinnedMessage != null)
                                      _VoicePlaybackProgressDivider(
                                        controller: playbackController,
                                      ),
                                  ],
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey(
                                    'hidden-listening-voice-banner',
                                  ),
                                ),
                        ),
                        if (pinnedMessage case final message?)
                          _PinnedMessageBanner(
                            message: message,
                            pinnedCount: pinnedCount,
                            onTap: onPinnedTap!,
                            onPreview: onPinnedPreview!,
                          ),
                      ],
                    ),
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

class _VoicePlaybackProgressDivider extends StatelessWidget {
  const _VoicePlaybackProgressDivider({required this.controller});

  final ChatVoicePlaybackController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final totalMilliseconds = controller.duration.value.inMilliseconds;
      final progress = totalMilliseconds <= 0
          ? 0.0
          : (controller.position.value.inMilliseconds / totalMilliseconds)
                .clamp(0.0, 1.0);

      return LinearProgressIndicator(
        value: progress,
        minHeight: _ChatMessageListState._topBannerProgressExtent,
        color: colorScheme.primary,
        backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
      );
    });
  }
}

class _ListeningVoiceBanner extends StatelessWidget {
  const _ListeningVoiceBanner({
    required this.message,
    required this.conversation,
    required this.controller,
    required this.onTap,
  });

  final ChatMessage message;
  final Conversation conversation;
  final ChatVoicePlaybackController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Obx(() {
        final currentPosition = controller.position.value;
        final isLoading = controller.isLoading.value;
        final isPlaying = controller.isPlaying.value;

        return Padding(
          padding: const .symmetric(vertical: 3),
          child: Row(
            children: [
              IconButton(
                tooltip: isPlaying
                    ? 'Pause voice message'
                    : 'Play voice message',
                onPressed: isLoading
                    ? null
                    : () => controller.toggleMessage(message),
                padding: .symmetric(horizontal: 10),
                constraints: const BoxConstraints(),
                style: const ButtonStyle(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: isLoading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 20,
                      ),
              ),
              const Gap(8),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppText(
                      text: conversation.displayNameForUser(
                        message.senderId,
                        fallback: message.sender?.name,
                      ),
                      color: colorScheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    const Gap(3),
                    AppText(
                      text: 'Voice message • ${currentPosition.formattedTime}',
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.4),
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
              ),

              const Gap(6),

              Row(
                crossAxisAlignment: .center,
                children: [
                  Column(
                    mainAxisSize: .min,
                    children: [
                      GestureDetector(
                        onTap: controller.toggleSpeed,
                        behavior: HitTestBehavior.translucent,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _SpeedDash(),

                              const SizedBox(height: 2),

                              AppText(
                                text: controller.stringSpeed,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.color
                                    ?.withValues(alpha: 0.4),
                                enableResponsive: false,
                              ),

                              const SizedBox(height: 2),

                              const _SpeedDash(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Gap(8),
                  IconButton(
                    tooltip: 'Close voice player',
                    padding: const .symmetric(horizontal: 10),
                    constraints: const BoxConstraints(),
                    style: const ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: controller.closePlayer,
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _PinnedMessageBanner extends StatelessWidget {
  const _PinnedMessageBanner({
    required this.message,
    required this.pinnedCount,
    required this.onTap,
    required this.onPreview,
  });

  final ChatMessage message;
  final int pinnedCount;
  final VoidCallback onTap;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          const Gap(10),
          SvgWidget(
            svg: AssetSVG.chatPinOutline,
            // width: 17,
            width: ResponsiveUtils.scale(17),
            color: theme.primaryColor,
          ),
          const Gap(9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  text: pinnedCount == 1
                      ? LocaleKeys.pinnedMessage
                      : LocaleKeys.pinnedMessageCount.trParams({
                          'count': pinnedCount.toString(),
                        }),
                  color: theme.primaryColor,
                  fontSize: 10,
                  // fontSize: ResponsiveUtils.scale(10),
                  fontWeight: FontWeight.w600,
                ),
                const Gap(1),
                AppText(
                  text: _messagePreview(message),
                  color: theme.textTheme.bodyMedium?.color?.withValues(
                    alpha: 0.7,
                  ),
                  fontSize: 11,
                  // fontSize: ResponsiveUtils.scale(11),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('pinned-message-preview-button'),
            tooltip: 'Preview pinned message',
            padding: const .all(8),
            constraints: const BoxConstraints(),
            style: const ButtonStyle(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onPreview,
            icon: Icon(
              Icons.view_agenda_outlined,
              // size: 18
              size: ResponsiveUtils.scale(18),
            ),
            color: theme.primaryColor,
          ),
        ],
      ),
    );
  }
}

String _messagePreview(ChatMessage message) {
  if (message.isDeleted) return LocaleKeys.thisMessageWasDeleted.tr;

  final content = message.content?.trim();
  if (content != null && content.isNotEmpty) return content;
  if (message.location != null) return message.location!.title;
  if (message.hasSticker) return 'Sticker';
  if (message.attachments.any(
    (attachment) => attachment.kind == AttachmentKind.VOICE,
  )) {
    return LocaleKeys.voiceMessage.tr;
  }
  if (message.hasAttachments) return LocaleKeys.attachment.tr;

  return LocaleKeys.message.tr;
}

class _ChatHistoryProfileCard extends StatefulWidget {
  const _ChatHistoryProfileCard({required this.conversation});

  final Conversation conversation;

  @override
  State<_ChatHistoryProfileCard> createState() =>
      _ChatHistoryProfileCardState();
}

class _ChatHistoryProfileCardState extends State<_ChatHistoryProfileCard> {
  bool _isFollowing = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: '${widget.conversation.profile.name} profile',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 130,
              child: AppSquircleClipper(
                child: CustomCachedImage(
                  image: widget.conversation.profile.imageUrl ?? '',
                  animatePlaceholder: false,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppText(
              text: widget.conversation.profile.name,
              textAlign: TextAlign.center,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            const Gap(16),
            const _MockHotelRating(),
            const Gap(18),
            Row(
              mainAxisSize: .max,
              mainAxisAlignment: .center,
              crossAxisAlignment: .center,
              children: [
                _ProfileActionButton(
                  label: _isFollowing
                      ? LocaleKeys.chatFollowing.tr
                      : LocaleKeys.chatFollow.tr,
                  foregroundColor: colorScheme.onPrimary,
                  onTap: () => setState(() => _isFollowing = !_isFollowing),
                ),

                const Gap(16),

                _ProfileActionButton(
                  label: LocaleKeys.viewProfile.tr,
                  foregroundColor: colorScheme.onPrimary,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${widget.conversation.profile.name} profile',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileActionButton extends StatelessWidget {
  const _ProfileActionButton({
    required this.label,
    required this.foregroundColor,
    required this.onTap,
  });

  final String label;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(19),
        ),
        child: AppText(
          text: label,
          fontSize: 12,
          color: foregroundColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _MockHotelRating extends StatelessWidget {
  const _MockHotelRating();

  @override
  Widget build(BuildContext context) {
    final mutedColor = Theme.of(
      context,
    ).textTheme.displayMedium?.color?.withValues(alpha: 0.68);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: .center,
        children: [
          ...List.generate(
            5,
            (_) => const Padding(
              padding: EdgeInsets.only(right: 1),
              child: SvgWidget(svg: AssetSVG.star, width: 14, height: 14),
            ),
          ),
          const Gap(8),
          AppText(
            text: '5.0',
            fontSize: 14,
            fontWeight: .w500,
            color: mutedColor,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AppText(text: '·', color: mutedColor, fontSize: 16),
          ),
          AppText(
            text: '12.54K followers',
            fontSize: 13,
            fontWeight: .w500,
            color: mutedColor,
          ),
        ],
      ),
    );
  }
}

class _OlderMessagesLoader extends StatelessWidget {
  const _OlderMessagesLoader();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: ChatShimmerLoadingWidget(width: 88, height: 14, radius: 7),
      ),
    );
  }
}

class _ChatDatePill extends StatelessWidget {
  const _ChatDatePill({required this.date, this.grouped = false});

  final DateTime? date;

  // In-list pills never overlap, so they can share one blur pass.
  final bool grouped;

  @override
  Widget build(BuildContext context) {
    final pillColor = Theme.of(context).textTheme.displayMedium?.color;

    return ChatBlurryBackground(
      borderRadius: BorderRadius.circular(16),
      blurSigma: 10,
      grouped: grouped,
      tint: pillColor?.withValues(alpha: 0.2),
      reduceOnLowEndDevices: true,
      reducedTint: pillColor?.withValues(alpha: 0.32),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      // Bundled font + even leading so metrics match on iOS and Android
      // (system Khmer fallback fonts differ per platform).
      child: Text(
        date == null ? '' : _formatDate(date!),
        textHeightBehavior: const TextHeightBehavior(
          leadingDistribution: TextLeadingDistribution.even,
        ),
        style: AppTextStyle(
          color: AppColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.4,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
    );
  }
}

class _ScrollToBottomVisibility extends StatelessWidget {
  const _ScrollToBottomVisibility({
    required this.showListenable,
    required this.child,
  });

  final ValueListenable<bool> showListenable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isRecording = VoiceRecordController.find.isRecording.value;
      return ValueListenableBuilder<bool>(
        valueListenable: showListenable,
        child: child,
        builder: (context, show, child) => AnimatedScale(
          scale: show && !isRecording ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: show ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: child,
          ),
        ),
      );
    });
  }
}

class _SentMessageEntryAnimation extends StatefulWidget {
  const _SentMessageEntryAnimation({
    super.key,
    required this.animate,
    required this.child,
    this.onAnimationStarted,
  });

  final bool animate;
  final Widget child;
  final VoidCallback? onAnimationStarted;

  @override
  State<_SentMessageEntryAnimation> createState() =>
      _SentMessageEntryAnimationState();
}

class _SentMessageEntryAnimationState extends State<_SentMessageEntryAnimation>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 300);

  static const double _startOffsetY = 32;

  static const double _startScale = 0.92;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _duration);

    if (widget.animate) {
      _controller.forward();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onAnimationStarted?.call();
      });
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = _controller.value;

        final moveProgress = Curves.easeOutCubic.transform(progress);

        final scaleProgress = Curves.easeOutCubic.transform(progress);

        final fadeProgress = Curves.easeOut.transform(progress);

        final offsetY = _startOffsetY * (1 - moveProgress);

        final scale = _startScale + ((1 - _startScale) * scaleProgress);

        final opacity = 0.65 + (0.35 * fadeProgress);

        return Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.bottomRight,
            child: Opacity(opacity: opacity.clamp(0.0, 1.0), child: child),
          ),
        );
      },
    );
  }
}

bool _isSameDay(DateTime? first, DateTime? second) {
  if (first == null || second == null) return false;

  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

String _formatDate(DateTime date) {
  final now = DateTime.now();

  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);

  if (day == today) {
    return LocaleKeys.today.tr;
  }

  if (day == today.subtract(const Duration(days: 1))) {
    return LocaleKeys.yesterday.tr;
  }

  final locale = AppTranslationController.find.locale.toString();

  if (day.year == today.year) {
    return _dateFormats
        .putIfAbsent('MMMd:$locale', () => DateFormat.MMMd(locale))
        .format(date);
  }

  return _dateFormats
      .putIfAbsent('yMMMd:$locale', () => DateFormat.yMMMd(locale))
      .format(date);
}

final Map<String, DateFormat> _dateFormats = {};

class _SpeedDash extends StatelessWidget {
  const _SpeedDash();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(
      context,
    ).textTheme.displayMedium?.color?.withValues(alpha: 0.4);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dash(color),
        const SizedBox(width: 3),
        _dash(color),
        const SizedBox(width: 3),
        _dash(color),
      ],
    );
  }

  Widget _dash(Color? color) {
    return Container(
      width: 5,
      height: 1,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

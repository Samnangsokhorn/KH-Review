import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/core/asset/asset_images.dart';

class ChatPinnedMessagesSheetResult {
  const ChatPinnedMessagesSheetResult._({
    this.messageId,
    this.unpinAll = false,
  });

  const ChatPinnedMessagesSheetResult.navigate(String messageId)
    : this._(messageId: messageId);

  const ChatPinnedMessagesSheetResult.unpinAll() : this._(unpinAll: true);

  final String? messageId;
  final bool unpinAll;
}

Future<ChatPinnedMessagesSheetResult?> showChatPinnedMessagesSheet(
  BuildContext context, {
  required List<ChatMessage> messages,
  String currentUserId = MockChatData.currentUserId,
}) {
  return showModalBottomSheet<ChatPinnedMessagesSheetResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.58),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.94,
      child: ChatPinnedMessagesSheet(
        messages: messages,
        currentUserId: currentUserId,
      ),
    ),
  );
}

class ChatPinnedMessagesSheet extends StatefulWidget {
  const ChatPinnedMessagesSheet({
    super.key,
    required this.messages,
    this.currentUserId = MockChatData.currentUserId,
  });

  final List<ChatMessage> messages;
  final String currentUserId;

  @override
  State<ChatPinnedMessagesSheet> createState() =>
      _ChatPinnedMessagesSheetState();
}

class _ChatPinnedMessagesSheetState extends State<ChatPinnedMessagesSheet> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) _searchController.clear();
    });
    if (_isSearching) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    } else {
      _searchFocusNode.unfocus();
    }
  }

  List<ChatMessage> get _visibleMessages {
    final query = _searchController.text.trim().toLowerCase();
    final chronological = widget.messages.reversed;
    if (query.isEmpty) return chronological.toList(growable: false);

    return chronological
        .where((message) {
          final sender = message.sender?.name.toLowerCase() ?? '';
          return sender.contains(query) ||
              _messageText(message).toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  void _navigate(ChatMessage message) {
    Navigator.of(
      context,
    ).pop(ChatPinnedMessagesSheetResult.navigate(message.id));
  }

  void _unpinAll() {
    Navigator.of(context).pop(const ChatPinnedMessagesSheetResult.unpinAll());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final visibleMessages = _visibleMessages;
    final backgroundImage = theme.brightness == Brightness.dark
        ? AssetImages.chatDarkBg
        : AssetImages.chatLightBg;

    return Material(
      key: const ValueKey('pinned-messages-sheet'),
      color: colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(backgroundImage),
            fit: BoxFit.cover,
            opacity: theme.brightness == Brightness.dark ? 0.46 : 0.3,
          ),
        ),
        child: Column(
          children: [
            _SheetHeader(
              count: widget.messages.length,
              isSearching: _isSearching,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              onSearchChanged: (_) => setState(() {}),
              onCloseSearch: _toggleSearch,
              onUnpinAll: _unpinAll,
            ),
            Expanded(
              child: visibleMessages.isEmpty
                  ? Center(
                      child: Text(
                        'No pinned messages found',
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.58),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      key: const ValueKey('pinned-messages-list'),
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
                      itemCount: visibleMessages.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final message = visibleMessages[index];
                        final previous = index == 0
                            ? null
                            : visibleMessages[index - 1];
                        final showDate =
                            previous == null ||
                            !_sameDay(
                              previous.createdAt.toLocal(),
                              message.createdAt.toLocal(),
                            );

                        return _PinnedMessageItem(
                          message: message,
                          currentUserId: widget.currentUserId,
                          showDate: showDate,
                          onNavigate: () => _navigate(message),
                        );
                      },
                    ),
            ),
            _SheetFooter(
              isSearching: _isSearching,
              onSearch: _toggleSearch,
              onUnpinAll: _unpinAll,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.count,
    required this.isSearching,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.onCloseSearch,
    required this.onUnpinAll,
  });

  final int count;
  final bool isSearching;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCloseSearch;
  final VoidCallback onUnpinAll;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChatBlurryBackground(
      key: const ValueKey('pinned-messages-blurry-header'),
      blurSigma: 18,
      tint: colorScheme.surface.withValues(alpha: 0.62),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            IconButton.filledTonal(
              key: const ValueKey('close-pinned-messages-sheet'),
              tooltip: isSearching ? 'Close search' : 'Close',
              onPressed: isSearching
                  ? onCloseSearch
                  : Navigator.of(context).pop,
              icon: const Icon(Icons.close_rounded),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: isSearching
                    ? TextField(
                        key: const ValueKey('pinned-messages-search-field'),
                        controller: searchController,
                        focusNode: searchFocusNode,
                        onChanged: onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Search pinned messages',
                          isDense: true,
                          filled: true,
                          fillColor: colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.82),
                          prefixIcon: const Icon(Icons.search_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      )
                    : Center(
                        key: const ValueKey('pinned-messages-count'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            '$count Pinned ${count == 1 ? 'Message' : 'Messages'}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            PopupMenuButton<String>(
              key: const ValueKey('pinned-messages-more-button'),
              tooltip: 'More',
              onSelected: (value) {
                if (value == 'unpin-all') onUnpinAll();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'unpin-all',
                  child: Text('Unpin all messages'),
                ),
              ],
              icon: const Icon(Icons.more_horiz_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedMessageItem extends StatelessWidget {
  const _PinnedMessageItem({
    required this.message,
    required this.currentUserId,
    required this.showDate,
    required this.onNavigate,
  });

  final ChatMessage message;
  final String currentUserId;
  final bool showDate;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    final isMine = message.senderId == currentUserId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          if (showDate) ...[
            _DatePill(date: message.createdAt.toLocal()),
            const SizedBox(height: 10),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: isMine
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              if (isMine) ...[
                _NavigateButton(
                  message: message,
                  onPressed: onNavigate,
                  isMine: isMine,
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: _PinnedBubble(message: message, isMine: isMine),
              ),
              if (!isMine) ...[
                const SizedBox(width: 8),
                _NavigateButton(
                  message: message,
                  onPressed: onNavigate,
                  isMine: isMine,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NavigateButton extends StatelessWidget {
  const _NavigateButton({
    required this.message,
    required this.onPressed,
    required this.isMine,
  });

  final ChatMessage message;
  final VoidCallback onPressed;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      key: ValueKey('navigate-to-pinned-${message.clientMessageId}'),
      tooltip: 'View in chat',
      onPressed: onPressed,
      icon: Icon(
        isMine ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
        size: 19,
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(38),
        maximumSize: const Size.square(38),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _PinnedBubble extends StatelessWidget {
  const _PinnedBubble({required this.message, required this.isMine});

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = isMine
        ? colorScheme.primary
        : colorScheme.surfaceContainerHighest;
    final foreground = isMine ? colorScheme.onPrimary : colorScheme.onSurface;
    final senderName = message.sender?.name;
    final reply = message.replyTo;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.72,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 10, 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMine && senderName != null) ...[
                Text(
                  senderName,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              if (reply != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(9, 6, 8, 6),
                  decoration: BoxDecoration(
                    color:
                        (isMine ? colorScheme.onPrimary : colorScheme.primary)
                            .withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(9),
                    border: Border(
                      left: BorderSide(
                        color: isMine
                            ? colorScheme.onPrimary
                            : colorScheme.primary,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reply.sender?.name ?? 'Message',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        reply.content?.trim().isNotEmpty == true
                            ? reply.content!.trim()
                            : 'Attachment',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground.withValues(alpha: 0.72),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
              ],
              Text(
                _messageText(message),
                key: ValueKey('pinned-message-${message.clientMessageId}'),
                style: TextStyle(color: foreground, fontSize: 15, height: 1.28),
              ),
              const SizedBox(height: 3),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  DateFormat('HH:mm').format(message.createdAt.toLocal()),
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.62),
                    fontSize: 10,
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

class _DatePill extends StatelessWidget {
  const _DatePill({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        DateFormat('MMMM d').format(date),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SheetFooter extends StatelessWidget {
  const _SheetFooter({
    required this.isSearching,
    required this.onSearch,
    required this.onUnpinAll,
  });

  final bool isSearching;
  final VoidCallback onSearch;
  final VoidCallback onUnpinAll;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChatBlurryBackground(
      key: const ValueKey('pinned-messages-blurry-footer'),
      blurSigma: 14,
      tint: colorScheme.surface.withValues(alpha: 0.62),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 9, 12, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.tonal(
              key: const ValueKey('unpin-all-messages'),
              onPressed: onUnpinAll,
              child: const Text('Unpin All Messages'),
            ),
            IconButton.filledTonal(
              key: const ValueKey('search-pinned-messages'),
              tooltip: isSearching ? 'Close search' : 'Search pinned messages',
              onPressed: onSearch,
              icon: Icon(
                isSearching ? Icons.close_rounded : Icons.search_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _messageText(ChatMessage message) {
  if (message.isDeleted) return 'This message was deleted';
  final content = message.content?.trim();
  if (content != null && content.isNotEmpty) return content;
  if (message.location case final location?) {
    final address = location.address?.trim();
    return address == null || address.isEmpty
        ? location.title
        : '${location.title}\n$address';
  }
  if (message.attachments.length == 1) {
    return message.attachments.first.previewLabel;
  }
  if (message.attachments.isNotEmpty) {
    return '${message.attachments.length} attachments';
  }
  return 'Message';
}

bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

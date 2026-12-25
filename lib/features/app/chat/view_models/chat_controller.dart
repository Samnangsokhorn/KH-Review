import 'dart:async';
import 'dart:io';
import '../chat.dart';

class ChatController extends GetxController {
  ChatController({Conversation? conversation, String? currentUserId})
    : conversation = conversation ?? MockChatData.mekongHotel,
      currentUserId = currentUserId ?? MockChatData.currentUserId;

  static const double fallbackComposerPickerHeight = 308;

  static ChatController get find => Get.find<ChatController>();

  static const _messagePageSize = 12;

  final Conversation conversation;
  final String currentUserId;

  MessageSender get currentUserSender {
    final user = conversation.memberForUser(currentUserId)?.user;
    return MessageSender(
      id: currentUserId,
      username: user?.username ?? 'me',
      displayName: user?.displayName ?? 'You',
      avatarUrl: user?.avatarUrl,
    );
  }

  String senderName(ChatMessage message) => conversation.displayNameForUser(
    message.senderId,
    fallback: message.sender?.name,
  );

  final TextEditingController messageTextController = TextEditingController();
  final FocusNode messageFocusNode = FocusNode();
  final replyingTo = Rxn<ChatMessage>();
  final editingMessage = Rxn<ChatMessage>();
  final isStickerPickerVisible = false.obs;
  final isEmojiPickerVisible = false.obs;
  final isComposerTransitioningToKeyboard = false.obs;
  final areComposeActionsExpanded = false.obs;
  double _composerPickerHeight = fallbackComposerPickerHeight;
  double _currentKeyboardHeight = 0;
  bool _hasMeasuredKeyboardHeight = false;
  bool _finishComposingWhenKeyboardCloses = false;
  bool _composerUnfocusUpdateScheduled = false;
  Timer? _pickerToKeyboardTimer;

  bool get isComposerPickerVisible =>
      isStickerPickerVisible.value || isEmojiPickerVisible.value;

  bool get isComposerPanelReserved =>
      isComposerPickerVisible || isComposerTransitioningToKeyboard.value;

  double get composerPickerHeight => _composerPickerHeight;

  void rememberKeyboardHeight(double height) {
    _currentKeyboardHeight = height;
    if (_finishComposingWhenKeyboardCloses &&
        height <= 0.5 &&
        !_composerUnfocusUpdateScheduled) {
      _composerUnfocusUpdateScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _composerUnfocusUpdateScheduled = false;
        if (!_finishComposingWhenKeyboardCloses ||
            _currentKeyboardHeight > 0.5 ||
            messageFocusNode.hasFocus) {
          return;
        }
        _finishComposingWhenKeyboardCloses = false;
        isComposing.value = false;
      });
    }

    if (height < 200) return;
    if (!_hasMeasuredKeyboardHeight || height > _composerPickerHeight) {
      _composerPickerHeight = height;
      _hasMeasuredKeyboardHeight = true;
    }
  }

  final ChatRepository _chatRepository = ChatRepository();
  Future<void>? _loadMoreOperation;
  final isLoadingMessages = true.obs;
  final isLoadingMoreMessages = false.obs;
  final Rx<MessagePage> messagePage = const MessagePage(
    messages: [],
    nextCursor: null,
    hasMore: false,
  ).obs;

  final isSelectingMessages = false.obs;
  final selectedMessageIds = <String>{}.obs;
  final selectedAttachmentIdsByMessage = <String, Set<String>>{}.obs;
  final isProcessingSelection = false.obs;

  List<ChatMessage> get selectedMessages {
    final selected = <ChatMessage>[];
    for (final message in messagePage.value.messages) {
      if (message.isDeleted) continue;
      if (selectedMessageIds.contains(message.clientMessageId)) {
        selected.add(message);
        continue;
      }
      final attachmentIds =
          selectedAttachmentIdsByMessage[message.clientMessageId];
      if (attachmentIds == null || attachmentIds.isEmpty) continue;
      selected.add(
        message.copyWith(
          attachments: message.attachments
              .where((attachment) => attachmentIds.contains(attachment.id))
              .toList(growable: false),
        ),
      );
    }
    selected.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return selected;
  }

  int get selectionCount =>
      selectedMessageIds.length +
      selectedAttachmentIdsByMessage.values.fold<int>(
        0,
        (count, attachmentIds) => count + attachmentIds.length,
      );

  bool get hasPartialAttachmentSelection =>
      selectedAttachmentIdsByMessage.values.any((ids) => ids.isNotEmpty);

  bool isAttachmentSelected(
    ChatMessage message,
    MessageAttachment attachment,
  ) =>
      selectedAttachmentIdsByMessage[message.clientMessageId]?.contains(
        attachment.id,
      ) ??
      false;

  void startMessageSelection(ChatMessage message) {
    if (message.isDeleted || isProcessingSelection.value) return;
    messageFocusNode.unfocus();
    closeComposerPicker();
    selectedMessageIds.clear();
    selectedAttachmentIdsByMessage.clear();
    if (_individuallySelectableAttachments(message).length <= 1) {
      selectedMessageIds.add(message.clientMessageId);
    }
    isSelectingMessages.value = true;
  }

  void startAttachmentSelection(
    ChatMessage message,
    MessageAttachment attachment,
  ) {
    if (message.isDeleted || isProcessingSelection.value) return;
    messageFocusNode.unfocus();
    closeComposerPicker();
    selectedMessageIds.clear();
    selectedAttachmentIdsByMessage.clear();
    selectedAttachmentIdsByMessage[message.clientMessageId] = {attachment.id};
    isSelectingMessages.value = true;
  }

  void toggleAttachmentSelection(
    ChatMessage message,
    MessageAttachment attachment,
  ) {
    if (message.isDeleted || isProcessingSelection.value) return;
    if (!isSelectingMessages.value) {
      startAttachmentSelection(message, attachment);
      return;
    }
    selectedMessageIds.remove(message.clientMessageId);
    final ids = Set<String>.of(
      selectedAttachmentIdsByMessage[message.clientMessageId] ?? const {},
    );
    if (!ids.remove(attachment.id)) ids.add(attachment.id);
    if (ids.isEmpty) {
      selectedAttachmentIdsByMessage.remove(message.clientMessageId);
    } else {
      selectedAttachmentIdsByMessage[message.clientMessageId] = ids;
    }
  }

  void toggleMessageSelection(ChatMessage message) {
    if (message.isDeleted || isProcessingSelection.value) return;
    if (!isSelectingMessages.value) {
      startMessageSelection(message);
      return;
    }
    if (!selectedMessageIds.remove(message.clientMessageId)) {
      selectedAttachmentIdsByMessage.remove(message.clientMessageId);
      selectedMessageIds.add(message.clientMessageId);
    }
  }

  void cancelMessageSelection() {
    if (isProcessingSelection.value) return;
    selectedMessageIds.clear();
    selectedAttachmentIdsByMessage.clear();
    isSelectingMessages.value = false;
  }

  void deleteSelectedMessages(bool deleteForEveryone) {
    final targets = selectedMessages;
    final allowEveryone = targets.every(
      (message) => message.senderId == currentUserId,
    );
    if (deleteForEveryone && !allowEveryone) return;
    final partialSelections = Map<String, Set<String>>.fromEntries(
      selectedAttachmentIdsByMessage.entries.map(
        (entry) => MapEntry(entry.key, Set<String>.of(entry.value)),
      ),
    );
    for (final message in targets) {
      final selectedAttachmentIds = partialSelections[message.clientMessageId];
      if (selectedAttachmentIds == null) {
        deleteMessage(message, deleteForEveryone);
        continue;
      }
      final original = messagePage.value.messages.firstWhere(
        (candidate) => candidate.clientMessageId == message.clientMessageId,
      );
      final remaining = original.attachments
          .where((attachment) => !selectedAttachmentIds.contains(attachment.id))
          .toList(growable: false);
      if (remaining.isEmpty) {
        deleteMessage(original, false);
      } else {
        messagePage.value = messagePage.value.copyWith(
          messages: messagePage.value.messages
              .map(
                (candidate) =>
                    candidate.clientMessageId == original.clientMessageId
                    ? candidate.copyWith(attachments: remaining)
                    : candidate,
              )
              .toList(growable: false),
        );
      }
    }
    cancelMessageSelection();
  }

  List<MessageAttachment> _individuallySelectableAttachments(
    ChatMessage message,
  ) => message.attachments
      .where((attachment) => attachment.isMedia && attachment.hasContent)
      .toList(growable: false);

  final isComposing = false.obs;

  final chatStatus = '';

  @override
  void onInit() {
    super.onInit();
    unawaited(ChatRecentEmojiService.load());
    ChatBlurPolicy.chatOpened();
    init();
    messageFocusNode.addListener(messageFocusListener);
  }

  void init() async {
    await fetchMessages();
  }

  void messageFocusListener() {
    if (messageFocusNode.hasFocus) {
      _finishComposingWhenKeyboardCloses = false;
      if (isComposerPickerVisible) _beginPickerToKeyboardTransition();
      areComposeActionsExpanded.value = false;
      isComposing.value = true;
    } else if (_currentKeyboardHeight > 0.5) {
      _finishComposingWhenKeyboardCloses = true;
    } else {
      _finishComposingWhenKeyboardCloses = false;
      isComposing.value = false;
    }
  }

  Future<void> fetchMessages() async {
    isLoadingMessages.value = true;
    try {
      final messagePage = await _chatRepository.fetchMessagePage(
        conversationId: conversation.id,
        userId: currentUserId,
        limit: _messagePageSize,
      );
      this.messagePage.value = messagePage;
    } finally {
      isLoadingMessages.value = false;
    }
  }

  Future<void> loadMoreMessages() async {
    final activeOperation = _loadMoreOperation;
    if (activeOperation != null) {
      await activeOperation;
      if (identical(_loadMoreOperation, activeOperation)) {
        _loadMoreOperation = null;
      }
      return;
    }

    final currentPage = messagePage.value;
    if (isLoadingMessages.value ||
        !currentPage.hasMore ||
        currentPage.nextCursor == null) {
      return;
    }

    final operation = _loadMoreMessagePage(currentPage);
    _loadMoreOperation = operation;
    try {
      await operation;
    } finally {
      if (identical(_loadMoreOperation, operation)) {
        _loadMoreOperation = null;
      }
    }
  }

  Future<void> _loadMoreMessagePage(MessagePage currentPage) async {
    isLoadingMoreMessages.value = true;
    try {
      final nextPage = await _chatRepository.fetchMessagePage(
        conversationId: conversation.id,
        userId: currentUserId,
        nextCursor: currentPage.nextCursor,
        limit: _messagePageSize,
      );

      final latestPage = messagePage.value;
      final loadedIds = latestPage.messages
          .map((message) => message.clientMessageId)
          .toSet();
      final olderMessages = nextPage.messages.where(
        (message) => !loadedIds.contains(message.clientMessageId),
      );

      messagePage.value = MessagePage(
        messages: [...latestPage.messages, ...olderMessages],
        nextCursor: nextPage.nextCursor,
        hasMore: nextPage.hasMore,
      );
    } finally {
      isLoadingMoreMessages.value = false;
    }
  }

  Future<bool> ensureMessageLoaded(String messageId) async {
    bool containsMessage() => messagePage.value.messages.any(
      (message) =>
          message.id == messageId || message.clientMessageId == messageId,
    );

    while (!containsMessage() && messagePage.value.hasMore) {
      final previousMessageCount = messagePage.value.messages.length;
      await loadMoreMessages();

      if (messagePage.value.messages.length == previousMessageCount) break;
    }

    return containsMessage();
  }

  List<ChatMessage> get pinnedMessages => messagePage.value.messages
      .where((message) => message.isPinned && !message.isDeleted)
      .toList(growable: false);

  ChatMessage? get pinnedMessage => pinnedMessages.firstOrNull;

  void togglePinMessage(ChatMessage targetMessage) {
    if (targetMessage.isDeleted) return;

    final shouldPin = !targetMessage.isPinned;
    final updatedMessages = messagePage.value.messages
        .map((message) {
          final isTarget =
              message.clientMessageId == targetMessage.clientMessageId;
          return isTarget ? message.copyWith(isPinned: shouldPin) : message;
        })
        .toList(growable: false);

    messagePage.value = messagePage.value.copyWith(messages: updatedMessages);
  }

  void unpinAllMessages() {
    final updatedMessages = messagePage.value.messages
        .map(
          (message) =>
              message.isPinned ? message.copyWith(isPinned: false) : message,
        )
        .toList(growable: false);
    messagePage.value = messagePage.value.copyWith(messages: updatedMessages);
  }

  void deleteMessage(ChatMessage targetMessage, bool deleteForEveryone) {
    bool isTarget(ChatMessage message) =>
        message.clientMessageId == targetMessage.clientMessageId;

    final updatedMessages = deleteForEveryone
        ? messagePage.value.messages
              .map(
                (message) => isTarget(message)
                    ? message.copyWith(
                        deletedAt: DateTime.now(),
                        isPinned: false,
                      )
                    : message,
              )
              .toList(growable: false)
        : messagePage.value.messages
              .where((message) => !isTarget(message))
              .toList(growable: false);

    final replyingMessage = replyingTo.value;
    if (replyingMessage != null && isTarget(replyingMessage)) {
      replyingTo.value = null;
    }
    final editing = editingMessage.value;
    if (editing != null && isTarget(editing)) {
      cancelEdit();
    }

    messagePage.value = messagePage.value.copyWith(messages: updatedMessages);
  }

  Future<void> forwardMessage(
    ChatMessage targetMessage,
    String conversationId,
  ) async {
    if (targetMessage.isDeleted) return;

    final now = DateTime.now();
    final localId = 'forward-${now.microsecondsSinceEpoch}';
    final forwardedMessage = ChatMessage(
      id: localId,
      clientMessageId: localId,
      conversationId: conversationId,
      senderId: currentUserId,
      content: targetMessage.content,
      createdAt: now,
      sender: currentUserSender,
      attachments: targetMessage.attachments,
      reactions: const [],
      sendingStatus: SendingStatus.delivered,
    );

    if (conversationId == conversation.id) {
      _insertLocalMessage(forwardedMessage);
      return;
    }

    await _chatRepository.sendMessage(message: forwardedMessage);
  }

  void startReply(ChatMessage message) {
    cancelEdit();
    replyingTo.value = message;
    messageFocusNode.requestFocus();
  }

  void cancelReply() {
    replyingTo.value = null;
  }

  void startEdit(ChatMessage message) {
    final content = message.content?.trim();
    if (message.isDeleted ||
        message.senderId != currentUserId ||
        message.isAutomatic ||
        message.hasAttachments ||
        message.hasLocation ||
        content == null ||
        content.isEmpty) {
      return;
    }

    cancelReply();
    closeComposerPicker();
    editingMessage.value = message;
    messageTextController
      ..text = content
      ..selection = TextSelection.collapsed(offset: content.length);
    messageFocusNode.requestFocus();
  }

  void cancelEdit({bool clearText = true}) {
    editingMessage.value = null;
    if (clearText) messageTextController.clear();
  }

  void showStickerPicker() {
    _cancelPickerToKeyboardTransition();
    messageFocusNode.unfocus();
    areComposeActionsExpanded.value = false;
    isEmojiPickerVisible.value = false;
    isStickerPickerVisible.value = true;
  }

  void closeStickerPicker() {
    isStickerPickerVisible.value = false;
  }

  void showEmojiPicker() {
    _cancelPickerToKeyboardTransition();
    messageFocusNode.unfocus();
    areComposeActionsExpanded.value = false;
    isStickerPickerVisible.value = false;
    isEmojiPickerVisible.value = true;
  }

  void closeComposerPicker() {
    _cancelPickerToKeyboardTransition();
    isStickerPickerVisible.value = false;
    isEmojiPickerVisible.value = false;
  }

  void dismissComposer() {
    if (messageFocusNode.hasFocus) messageFocusNode.unfocus();
    if (isComposerPickerVisible) closeComposerPicker();
  }

  void expandComposeActions() {
    areComposeActionsExpanded.value = true;
  }

  void collapseComposeActions() {
    areComposeActionsExpanded.value = false;
  }

  void _beginPickerToKeyboardTransition() {
    _pickerToKeyboardTimer?.cancel();
    isComposerTransitioningToKeyboard.value = true;
    isStickerPickerVisible.value = false;
    isEmojiPickerVisible.value = false;
    _pickerToKeyboardTimer = Timer(const Duration(milliseconds: 320), () {
      isComposerTransitioningToKeyboard.value = false;
      _pickerToKeyboardTimer = null;
    });
  }

  void _cancelPickerToKeyboardTransition() {
    _pickerToKeyboardTimer?.cancel();
    _pickerToKeyboardTimer = null;
    isComposerTransitioningToKeyboard.value = false;
  }

  void toggleComposerPicker() {
    if (isComposerPickerVisible) {
      _beginPickerToKeyboardTransition();
      messageFocusNode.requestFocus();
      return;
    }

    if (messageTextController.text.trim().isNotEmpty) {
      showEmojiPicker();
    } else {
      showStickerPicker();
    }
  }

  void toggleStickerPicker() {
    if (isStickerPickerVisible.value) {
      closeStickerPicker();
      messageFocusNode.requestFocus();
      return;
    }

    showStickerPicker();
  }

  void toggleReaction(ChatMessage message, String emoji) {
    final messages = messagePage.value.messages;
    final messageIndex = messages.indexWhere(
      (item) => item.clientMessageId == message.clientMessageId,
    );
    if (messageIndex == -1) return;

    final currentMessage = messages[messageIndex];
    final currentReaction = currentMessage.reactions
        .where((reaction) => reaction.userId == currentUserId)
        .firstOrNull;
    final reactions = currentMessage.reactions
        .where((reaction) => reaction.userId != currentUserId)
        .toList();

    if (currentReaction?.emoji != emoji) {
      final now = DateTime.now();
      reactions.add(
        MessageReaction(
          id: 'local-reaction-${now.microsecondsSinceEpoch}',
          userId: currentUserId,
          emoji: emoji,
          createdAt: now,
          user: conversation.memberForUser(currentUserId)?.user,
        ),
      );
    }

    final updatedMessages = List<ChatMessage>.of(messages);
    updatedMessages[messageIndex] = currentMessage.copyWith(
      reactions: reactions,
    );
    messagePage.value = messagePage.value.copyWith(messages: updatedMessages);
  }

  void sendTextMessage() {
    final text = messageTextController.text.trim();
    if (text.isEmpty) return;

    final editing = editingMessage.value;
    if (editing != null) {
      final messages = messagePage.value.messages;
      final messageIndex = messages.indexWhere(
        (message) => message.clientMessageId == editing.clientMessageId,
      );

      if (messageIndex != -1) {
        final updatedMessages = List<ChatMessage>.of(messages);
        updatedMessages[messageIndex] = messages[messageIndex].copyWith(
          content: text,
          editedAt: DateTime.now(),
        );
        messagePage.value = messagePage.value.copyWith(
          messages: updatedMessages,
        );
      }

      messageTextController.clear();
      editingMessage.value = null;
      return;
    }

    final now = DateTime.now();
    final localId = now.microsecondsSinceEpoch.toString();
    final repliedMessage = replyingTo.value;

    final message = ChatMessage(
      id: 'local-text-$localId',
      clientMessageId: 'local-text-$localId',
      conversationId: conversation.id,
      senderId: currentUserId,
      createdAt: now,
      content: text,
      replyToId: repliedMessage?.id,
      replyTo: repliedMessage == null ? null : _replySnapshot(repliedMessage),
      attachments: const [],
      reactions: const [],
      sendingStatus: SendingStatus.sending,
      sender: currentUserSender,
    );

    messageTextController.clear();
    cancelReply();
    _insertLocalMessage(message);
  }

  void addLocalVoiceMessage({
    required String path,
    required Duration duration,
    required List<int> waveform,
    bool clearReply = true,
  }) {
    final now = DateTime.now();
    final localId = now.microsecondsSinceEpoch.toString();
    final repliedMessage = replyingTo.value;

    final message = ChatMessage(
      id: 'local-voice-$localId',
      clientMessageId: 'local-voice-$localId',
      conversationId: conversation.id,
      senderId: currentUserId,
      createdAt: now,
      content: null,
      replyToId: repliedMessage?.id,
      replyTo: repliedMessage == null ? null : _replySnapshot(repliedMessage),
      attachments: [
        MessageAttachment(
          id: 'local-attachment-$localId',
          kind: AttachmentKind.VOICE,
          originalName: path.split('/').last,
          mimeType: 'audio/mp4',
          durationMs: duration.inMilliseconds,
          waveform: waveform,
          createdAt: now,
          contentUrl: path,
        ),
      ],
      reactions: const [],
      sendingStatus: SendingStatus.sending,
      sender: currentUserSender,
    );

    if (clearReply) cancelReply();
    _insertLocalMessage(message);
  }

  Future<void> addLocalMediaMessage(
    List<CustomAssetModel> assets, {
    String? caption,
  }) async {
    if (assets.isEmpty) return;

    final now = DateTime.now();
    final attachments = <MessageAttachment>[];

    for (var index = 0; index < assets.length; index++) {
      final asset = assets[index];
      final entity = asset.assetEntity;
      final file =
          asset.croppedFile ?? asset.trimmedFile ?? await entity.originFile;
      if (file == null) continue;

      final isVideo = entity.type == .video;
      final mimeType = await entity.mimeTypeAsync;
      final duration = asset.trimmedDuration ?? entity.videoDuration;
      final originalName = entity.title ?? await entity.titleAsync;

      attachments.add(
        MessageAttachment(
          id: 'local-media-${now.microsecondsSinceEpoch}-$index',
          kind: isVideo ? AttachmentKind.VIDEO : AttachmentKind.IMAGE,
          originalName: originalName,
          mimeType: mimeType ?? (isVideo ? 'video/mp4' : 'image/jpeg'),
          size: await file.length(),
          durationMs: isVideo ? duration.inMilliseconds : null,
          width: entity.width,
          height: entity.height,
          waveform: const [],
          createdAt: now,
          contentUrl: file.path,
        ),
      );
    }

    if (attachments.isEmpty) return;
    _insertAttachmentMessage(
      idPrefix: 'local-media',
      now: now,
      attachments: attachments,
      content: caption?.trim().isEmpty == true ? null : caption?.trim(),
    );
  }

  Future<void> addLocalPickedMedia(
    List<ChatLocalMedia> media, {
    String? caption,
  }) async {
    if (media.isEmpty) return;

    final now = DateTime.now();
    final attachments = <MessageAttachment>[];

    for (var index = 0; index < media.length; index++) {
      final pickedMedia = media[index];
      final file = File(pickedMedia.path);
      if (!await file.exists()) continue;

      final mimeType =
          pickedMedia.mimeType ?? _mimeTypeForFileName(pickedMedia.name);
      final isVideo = mimeType.startsWith('video/');
      String? thumbnailPath;

      if (isVideo) {
        try {
          final thumbnail = await VideoThumbnail.thumbnailFile(
            video: file.path,
            maxWidth: 720,
            quality: 75,
          );
          thumbnailPath = thumbnail.path;
        } catch (error) {
          debugPrint('Chat video thumbnail error: $error');
        }
      }

      attachments.add(
        MessageAttachment(
          id: 'local-native-media-${now.microsecondsSinceEpoch}-$index',
          kind: isVideo ? AttachmentKind.VIDEO : AttachmentKind.IMAGE,
          originalName: pickedMedia.name,
          mimeType: mimeType,
          size: await file.length(),
          waveform: const [],
          createdAt: now,
          contentUrl: file.path,
          thumbnailUrl: thumbnailPath,
        ),
      );
    }

    if (attachments.isEmpty) return;
    _insertAttachmentMessage(
      idPrefix: 'local-native-media',
      now: now,
      attachments: attachments,
      content: caption?.trim().isEmpty == true ? null : caption?.trim(),
    );
  }

  void addLocalStickerMessage({required String emoji, required String url}) {
    final now = DateTime.now();
    _insertAttachmentMessage(
      idPrefix: 'local-sticker',
      now: now,
      attachments: [
        MessageAttachment(
          id: 'local-sticker-attachment-${now.microsecondsSinceEpoch}',
          kind: AttachmentKind.STICKER,
          originalName: emoji,
          mimeType: 'image/webp',
          width: 512,
          height: 512,
          waveform: const [],
          createdAt: now,
          contentUrl: url,
        ),
      ],
    );
    unawaited(
      ChatRecentStickerService.promote(ChatSticker(emoji: emoji, url: url)),
    );
  }

  void addLocalLocationMessage(ChatLocation location) {
    final now = DateTime.now();
    final localId = now.microsecondsSinceEpoch.toString();
    final repliedMessage = replyingTo.value;

    final message = ChatMessage(
      id: 'local-location-$localId',
      clientMessageId: 'local-location-$localId',
      conversationId: conversation.id,
      senderId: currentUserId,
      createdAt: now,
      replyToId: repliedMessage?.id,
      replyTo: repliedMessage == null ? null : _replySnapshot(repliedMessage),
      location: location,
      attachments: const [],
      reactions: const [],
      sendingStatus: SendingStatus.sending,
      sender: currentUserSender,
    );

    cancelReply();
    _insertLocalMessage(message);
  }

  Future<void> addLocalCameraImage({
    required String path,
    required String originalName,
    String? mimeType,
  }) async {
    final now = DateTime.now();
    final file = File(path);
    _insertAttachmentMessage(
      idPrefix: 'local-camera-image',
      now: now,
      attachments: [
        MessageAttachment(
          id: 'local-camera-attachment-${now.microsecondsSinceEpoch}',
          kind: AttachmentKind.IMAGE,
          originalName: originalName,
          mimeType: mimeType ?? 'image/jpeg',
          size: await file.length(),
          waveform: const [],
          createdAt: now,
          contentUrl: path,
        ),
      ],
    );
  }

  Future<void> addLocalFileMessage(List<String> paths) async {
    if (paths.isEmpty) return;

    final now = DateTime.now();
    final attachments = <MessageAttachment>[];
    for (var index = 0; index < paths.length; index++) {
      final file = File(paths[index]);
      if (!await file.exists()) continue;

      final name = file.uri.pathSegments.isEmpty
          ? 'Document'
          : file.uri.pathSegments.last;
      attachments.add(
        MessageAttachment(
          id: 'local-file-${now.microsecondsSinceEpoch}-$index',
          kind: AttachmentKind.FILE,
          originalName: name,
          mimeType: _mimeTypeForFileName(name),
          size: await file.length(),
          waveform: const [],
          createdAt: now,
          contentUrl: file.path,
        ),
      );
    }

    if (attachments.isEmpty) return;
    _insertAttachmentMessage(
      idPrefix: 'local-file',
      now: now,
      attachments: attachments,
    );
  }

  void _insertAttachmentMessage({
    required String idPrefix,
    required DateTime now,
    required List<MessageAttachment> attachments,
    String? content,
  }) {
    final localId = now.microsecondsSinceEpoch.toString();
    final repliedMessage = replyingTo.value;
    final message = ChatMessage(
      id: '$idPrefix-$localId',
      clientMessageId: '$idPrefix-$localId',
      conversationId: conversation.id,
      senderId: currentUserId,
      createdAt: now,
      content: content,
      replyToId: repliedMessage?.id,
      replyTo: repliedMessage == null ? null : _replySnapshot(repliedMessage),
      attachments: attachments,
      reactions: const [],
      sendingStatus: SendingStatus.sending,
      sender: currentUserSender,
    );

    cancelReply();
    _insertLocalMessage(message);
  }

  List<MessageAttachment> get recentFileAttachments {
    final seen = <String>{};
    final recent = <MessageAttachment>[];

    for (final message in messagePage.value.messages) {
      if (message.isDeleted) continue;
      for (final attachment in message.attachments) {
        if (attachment.kind != AttachmentKind.FILE || !attachment.hasContent) {
          continue;
        }
        final key = attachment.contentUrl?.trim().isNotEmpty == true
            ? attachment.contentUrl!.trim()
            : '${attachment.originalName}:${attachment.size ?? 0}';
        if (!seen.add(key)) continue;
        recent.add(attachment);
        if (recent.length == 20) return recent;
      }
    }

    return recent;
  }

  void resendFileAttachment(MessageAttachment attachment) {
    if (attachment.kind != AttachmentKind.FILE || !attachment.hasContent) {
      return;
    }

    final now = DateTime.now();
    _insertAttachmentMessage(
      idPrefix: 'local-recent-file',
      now: now,
      attachments: [
        MessageAttachment(
          id: 'local-recent-file-attachment-${now.microsecondsSinceEpoch}',
          kind: AttachmentKind.FILE,
          originalName: attachment.originalName,
          mimeType: attachment.mimeType,
          size: attachment.size,
          waveform: const [],
          createdAt: now,
          contentUrl: attachment.contentUrl,
          thumbnailUrl: attachment.thumbnailUrl,
        ),
      ],
    );
  }

  void _insertLocalMessage(ChatMessage message) {
    messagePage.value = messagePage.value.copyWith(
      messages: [message, ...messagePage.value.messages],
    );
  }

  ReplyMessage _replySnapshot(ChatMessage message) {
    return ReplyMessage(
      id: message.id,
      content: message.content,
      sender: message.sender,
      attachments: message.attachments,
      location: message.location,
    );
  }

  @override
  void onClose() {
    ChatBlurPolicy.chatClosed();
    _pickerToKeyboardTimer?.cancel();
    messageTextController.dispose();
    messageFocusNode.removeListener(messageFocusListener);
    messageFocusNode.dispose();
    super.onClose();
  }
}

String _mimeTypeForFileName(String fileName) {
  final extension = fileName.split('.').last.toLowerCase();
  return switch (extension) {
    'pdf' => 'application/pdf',
    'doc' => 'application/msword',
    'docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls' => 'application/vnd.ms-excel',
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt' => 'application/vnd.ms-powerpoint',
    'pptx' =>
      'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'zip' => 'application/zip',
    'txt' => 'text/plain',
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'gif' => 'image/gif',
    'mp4' => 'video/mp4',
    'mov' => 'video/quicktime',
    _ => 'application/octet-stream',
  };
}

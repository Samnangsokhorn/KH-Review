import 'dart:math' as math;
import '../../chat.dart';

class ChatScreen extends GetView<ChatController> {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final conversation = controller.conversation;
    final profile = conversation.profile;
    return Obx(() {
      final selecting = controller.isSelectingMessages.value;
      final busy = controller.isProcessingSelection.value;
      final scaffold = AppScaffold(
        onTap: controller.dismissComposer,
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: selecting
              ? IconButton(
                  tooltip: 'Cancel selection',
                  onPressed: busy ? null : controller.cancelMessageSelection,
                  icon: const Icon(Icons.close),
                )
              : null,
          title: selecting
              ? Text('${controller.selectionCount} selected')
              : Row(
                  children: [
                    SizedBox(
                      width: 42,
                      height: 42,
                      child: AppSquircleClipper(
                        child: CustomCachedImage(
                          image: profile.imageUrl ?? '',
                          animatePlaceholder: false,
                          memCacheWidth: 168,
                        ),
                      ),
                    ),

                    const Gap(12),

                    Expanded(
                      child: Column(
                        mainAxisSize: .min,
                        crossAxisAlignment: .start,
                        children: [
                          AppText(
                            text: profile.name,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          const Gap(5),
                          AppText(
                            text: profile.subtitle ?? '',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.color
                                ?.withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,

          systemOverlayStyle: Theme.brightnessOf(context) == .dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,

          flexibleSpace: ChatBlurryBackground(
            blurSigma: 18,
            tint: Theme.of(
              context,
            ).scaffoldBackgroundColor.withValues(alpha: 0.72),
            reduceOnLowEndDevices: true,
            reducedTint: Theme.of(
              context,
            ).scaffoldBackgroundColor.withValues(alpha: 0.86),
            child: const SizedBox.expand(),
          ),

          actions: selecting
              ? []
              : [
                  GestureDetector(
                    onTap: () {},
                    behavior: .translucent,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: SvgWidget(
                        svg: AssetSVG.chatCall,
                        width: 20,
                        height: 20,
                        color: Theme.of(context).textTheme.displayMedium?.color,
                      ),
                    ),
                  ),
                ],
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                Theme.brightnessOf(context) == .dark
                    ? AssetImages.chatDarkBg
                    : AssetImages.chatLightBg,
              ),
              fit: BoxFit.cover,
            ),
            color: context.theme.colorScheme.surface,
          ),
          child: Stack(
            children: [
              Positioned.fill(child: _KeyboardAwareMessageList(controller)),
              Align(
                alignment: Alignment.bottomCenter,
                child: selecting
                    ? ChatMessageSelectionBar(controller: controller)
                    : const MessageCompose(),
              ),
            ],
          ),
        ),
      );

      final pickerVisible = controller.isComposerPickerVisible;

      return PopScope<void>(
        canPop: !pickerVisible && !selecting,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (selecting) {
            controller.cancelMessageSelection();
          } else if (pickerVisible) {
            controller.closeComposerPicker();
          }
        },
        child: scaffold,
      );
    });
  }
}

class _KeyboardAwareMessageList extends StatefulWidget {
  const _KeyboardAwareMessageList(this.controller);

  final ChatController controller;

  @override
  State<_KeyboardAwareMessageList> createState() =>
      _KeyboardAwareMessageListState();
}

class _KeyboardAwareMessageListState extends State<_KeyboardAwareMessageList> {
  final ValueNotifier<double> _bottomContentInset = ValueNotifier(0);
  late final Widget _messageList = _ReactiveChatMessageList(
    widget.controller,
    bottomContentInset: _bottomContentInset,
  );

  @override
  void dispose() {
    _bottomContentInset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selecting = widget.controller.isSelectingMessages.value;
      final hasComposerPreview =
          widget.controller.replyingTo.value != null ||
          widget.controller.editingMessage.value != null;
      final reservedPanelHeight = widget.controller.isComposerPanelReserved
          ? widget.controller.composerPickerHeight
          : 0.0;

      return KeyboardInsetBuilder(
        child: _messageList,
        builder: (context, keyboardHeight, child) {
          widget.controller.rememberKeyboardHeight(keyboardHeight);
          final bottomPanelHeight = math.max(
            keyboardHeight,
            reservedPanelHeight,
          );
          final composerInset = selecting
              ? ChatMessageSelectionBar.height +
                    MediaQuery.paddingOf(context).bottom
              : MessageCompose.baseOverlayExtent +
                    MessageCompose.bottomSpacing(context, keyboardHeight) +
                    (hasComposerPreview
                        ? MessageCompose.replyOverlayExtent
                        : 0) +
                    bottomPanelHeight +
                    (hasComposerPreview ? 20 : 16);

          if (_bottomContentInset.value != composerInset) {
            _bottomContentInset.value = composerInset;
          }

          return child!;
        },
      );
    });
  }
}

class _ReactiveChatMessageList extends StatelessWidget {
  const _ReactiveChatMessageList(
    this.controller, {
    required this.bottomContentInset,
  });

  final ChatController controller;
  final ValueListenable<double> bottomContentInset;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingMessages.value) {
        return const ChatMessagesShimmer();
      }

      return ChatMessageList(
        isSelecting: controller.isSelectingMessages.value,
        selectedMessageIds: controller.selectedMessageIds.toSet(),
        selectedAttachmentIdsByMessage: controller
            .selectedAttachmentIdsByMessage
            .map((key, value) => MapEntry(key, Set<String>.of(value))),
        onSelect: controller.toggleMessageSelection,
        onToggleAttachmentSelection: controller.toggleAttachmentSelection,
        conversation: controller.conversation,
        currentUserId: controller.currentUserId,
        messages: controller.messagePage.value.messages,
        pinnedMessages: controller.pinnedMessages,
        hasMore: controller.messagePage.value.hasMore,
        isLoadingMore: controller.isLoadingMoreMessages.value,
        bottomContentInsetListenable: bottomContentInset,
        onLoadMore: controller.loadMoreMessages,
        onEnsureMessageLoaded: controller.ensureMessageLoaded,
        onReply: controller.startReply,
        onEdit: controller.startEdit,
        onTogglePin: controller.togglePinMessage,
        onUnpinAll: controller.unpinAllMessages,
        onDelete: controller.deleteMessage,
        onForward: controller.forwardMessage,
        onReaction: controller.toggleReaction,
        deleteForEveryoneName: controller.conversation.profile.name,
      );
    });
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/services/chat_message_clipboard_service.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_delete_message_dialog.dart';
import 'package:travel_project/features/app/chat/views/widgets/dialogs/chat_forward_message_sheet.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';

class ChatMessageSelectionBar extends StatelessWidget {
  const ChatMessageSelectionBar({super.key, required this.controller});

  static const double height = 64;

  final ChatController controller;

  Future<void> _copy(BuildContext context) async {
    final messages = controller.selectedMessages;
    await _run(context, () async {
      await ChatMessageClipboardService.copyMessages(messages);
    }, 'Messages copied');
  }

  Future<void> _forward(BuildContext context) async {
    final messages = controller.selectedMessages;
    final selection = await showChatForwardMessageSheet(context);
    if (!context.mounted ||
        selection == null ||
        selection.destinations.isEmpty) {
      return;
    }
    await _run(context, () async {
      for (final destination in selection.destinations) {
        for (final message in messages) {
          await controller.forwardMessage(message, destination.id);
        }
      }
    }, 'Messages forwarded');
  }

  Future<void> _delete(BuildContext context) async {
    final messages = controller.selectedMessages;
    final selectedCount = controller.selectionCount;
    final selectionLabel = controller.hasPartialAttachmentSelection
        ? 'item${selectedCount == 1 ? '' : 's'}'
        : 'message${selectedCount == 1 ? '' : 's'}';
    final result = await showDialog<ChatDeleteMessageResult>(
      context: context,
      builder: (_) => ChatDeleteMessageDialog(
        recipientName: controller.conversation.profile.name,
        title: 'Delete $selectedCount selected $selectionLabel?',
        allowDeleteForEveryone: messages.every(
          (message) =>
              !controller.hasPartialAttachmentSelection &&
              message.senderId == controller.currentUserId,
        ),
      ),
    );
    if (!context.mounted || result == null) return;
    controller.deleteSelectedMessages(result.deleteForEveryone);
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String success,
  ) async {
    if (controller.isProcessingSelection.value) return;
    controller.isProcessingSelection.value = true;
    var completed = false;
    try {
      await action();
      completed = true;
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(success)));
      }
    } catch (error, stackTrace) {
      debugPrint('CHAT_SELECTION: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not complete the action. Some messages may have been processed.',
            ),
          ),
        );
      }
    } finally {
      controller.isProcessingSelection.value = false;
      if (completed) controller.cancelMessageSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final messages = controller.selectedMessages;
      final busy = controller.isProcessingSelection.value;
      final enabled = messages.isNotEmpty && !busy;
      final canCopy =
          enabled &&
          messages.every(
            (message) =>
                !message.hasSticker &&
                !message.hasLocation &&
                !message.attachments.any(
                  (attachment) =>
                      attachment.kind == AttachmentKind.VOICE ||
                      attachment.kind == AttachmentKind.FILE,
                ),
          );
      return ChatBlurryBackground(
        blurSigma: 18,
        tint: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: height,
            child: busy
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton.icon(
                        onPressed: canCopy ? () => _copy(context) : null,
                        icon: const Icon(Icons.copy_outlined),
                        label: const Text('Copy'),
                      ),
                      TextButton.icon(
                        onPressed: enabled ? () => _forward(context) : null,
                        icon: const Icon(Icons.forward_outlined),
                        label: const Text('Forward'),
                      ),
                      TextButton.icon(
                        onPressed: enabled ? () => _delete(context) : null,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete'),
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    });
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
// import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_message_preview.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';

typedef ChatComposerPasteCallback = Future<void> Function(BuildContext context);

class ChatComposerInput extends StatelessWidget {
  const ChatComposerInput({
    super.key,
    required this.textController,
    required this.focusNode,
    required this.isPickerVisible,
    required this.onTap,
    required this.onTogglePicker,
    required this.onPaste,
    required this.onCancelEdit,
    this.editingMessage,
  });

  final TextEditingController textController;
  final FocusNode focusNode;
  final bool isPickerVisible;
  final VoidCallback onTap;
  final VoidCallback onTogglePicker;
  final ChatComposerPasteCallback onPaste;
  final ChatMessage? editingMessage;
  final VoidCallback onCancelEdit;

  @override
  Widget build(BuildContext context) {
    final animatedContent = AnimatedSize(
      key: const ValueKey('compose-input'),
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (editingMessage != null)
            ChatComposerMessagePreview(
              message: editingMessage!,
              title: LocaleKeys.edit.tr,
              closeTooltip: LocaleKeys.edit.tr,
              onClose: onCancelEdit,
            ),
          _ComposerTextField(
            textController: textController,
            focusNode: focusNode,
            isPickerVisible: isPickerVisible,
            onTap: onTap,
            onTogglePicker: onTogglePicker,
            onPaste: onPaste,
          ),
        ],
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            ChatLayout.composerControlSize(context) / 2,
          ),
          boxShadow: [
            BoxShadow(
              // color: Colors.black.withValues(alpha: 0.08),
              color:
                  Theme.of(
                    context,
                  ).textTheme.bodyMedium?.color?.withValues(alpha: 0.08) ??
                  Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            ChatLayout.composerControlSize(context) / 2,
          ),
          child: ChatBlurryBackground(
            key: const ValueKey('compose-input-background'),
            borderRadius: BorderRadius.circular(
              ChatLayout.composerControlSize(context) / 2,
            ),
            blurSigma: 10,
            grouped: true,
            tint: Theme.of(context).cardColor.withValues(alpha: 0.72),
            reduceOnLowEndDevices: true,
            reducedTint: Theme.of(context).cardColor.withValues(alpha: 0.84),
            child: animatedContent,
          ),
        ),
      ),
    );
  }
}

class _ComposerTextField extends StatelessWidget {
  const _ComposerTextField({
    required this.textController,
    required this.focusNode,
    required this.isPickerVisible,
    required this.onTap,
    required this.onTogglePicker,
    required this.onPaste,
  });

  final TextEditingController textController;
  final FocusNode focusNode;
  final bool isPickerVisible;
  final VoidCallback onTap;
  final VoidCallback onTogglePicker;
  final ChatComposerPasteCallback onPaste;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyV, control: true):
            _RichPasteIntent(),
        SingleActivator(LogicalKeyboardKey.keyV, meta: true):
            _RichPasteIntent(),
      },
      child: Actions(
        actions: {
          _RichPasteIntent: CallbackAction<_RichPasteIntent>(
            onInvoke: (_) {
              unawaited(onPaste(context));
              return null;
            },
          ),
        },
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: ChatLayout.composerControlSize(context) - (0.6 * 2),
              ),
              child: TextField(
                key: const ValueKey('text-field'),
                controller: textController,
                focusNode: focusNode,
                minLines: 1,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(fontSize: 14, height: 1.2),
                onTap: onTap,
                contextMenuBuilder: _buildContextMenu,
                decoration: InputDecoration(
                  constraints: BoxConstraints(
                    minHeight:
                        ChatLayout.composerControlSize(context) - (0.6 * 2),
                  ),
                  hintText: '${LocaleKeys.message.tr}...',
                  hintStyle: TextStyle(fontSize: 14, height: 1.2),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.fromLTRB(
                    ChatLayout.composerControlSize(context),
                    9 +
                        (ChatLayout.composerControlSize(context) -
                                ChatLayout.composerDesignSize) /
                            2,
                    ChatLayout.composerControlSize(context),
                    9 +
                        (ChatLayout.composerControlSize(context) -
                                ChatLayout.composerDesignSize) /
                            2,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: textController,
              builder: (context, value, _) => _PickerToggleButton(
                hasText: value.text.trim().isNotEmpty,
                isPickerVisible: isPickerVisible,
                onPressed: onTogglePicker,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    void paste() {
      // The menu's context is unmounted when the toolbar closes. Keep the
      // editable field's context alive for the asynchronous clipboard read.
      final fieldContext = editableTextState.context;
      ContextMenuController.removeAny();
      unawaited(onPaste(fieldContext));
    }

    final items = editableTextState.contextMenuButtonItems
        .map(
          (item) => item.type == ContextMenuButtonType.paste
              ? item.copyWith(onPressed: paste)
              : item,
        )
        .toList(growable: true);

    if (!items.any((item) => item.type == ContextMenuButtonType.paste)) {
      items.add(
        ContextMenuButtonItem(
          type: ContextMenuButtonType.paste,
          onPressed: paste,
        ),
      );
    }

    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: items,
    );
  }
}

class _PickerToggleButton extends StatelessWidget {
  const _PickerToggleButton({
    required this.hasText,
    required this.isPickerVisible,
    required this.onPressed,
  });

  final bool hasText;
  final bool isPickerVisible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return SizedBox.square(
      dimension: ChatLayout.composerControlSize(context),
      child: IconButton(
        key: const ValueKey('composer-picker-toggle-button'),
        tooltip: isPickerVisible
            ? 'Show keyboard'
            : hasText
            ? 'Emojis'
            : 'Stickers',
        onPressed: onPressed,
        icon: isPickerVisible
            ? Icon(Icons.keyboard_alt_outlined, size: 20, color: color)
            : hasText
            ? Icon(Icons.emoji_emotions_outlined, size: 22, color: color)
            : SvgWidget(
                svg: AssetSVG.chatStickerOutline,
                width: 24,
                height: 24,
                color: color,
              ),
      ),
    );
  }
}

class _RichPasteIntent extends Intent {
  const _RichPasteIntent();
}

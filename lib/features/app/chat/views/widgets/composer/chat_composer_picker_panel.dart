import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/features/app/chat/models/chat_sticker.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_sticker_picker.dart';

/// Hosts the custom emoji or sticker picker while preserving keyboard space.
class ChatComposerPickerPanel extends StatefulWidget {
  const ChatComposerPickerPanel({
    super.key,
    required this.keyboardHeight,
    required this.pickerHeight,
    required this.reservePickerSpace,
    required this.isVisible,
    required this.showEmojiPicker,
    required this.textController,
    required this.onStickerSelected,
  });

  final double keyboardHeight;
  final double pickerHeight;
  final bool reservePickerSpace;
  final bool isVisible;
  final bool showEmojiPicker;
  final TextEditingController textController;
  final ValueChanged<ChatSticker> onStickerSelected;

  @override
  State<ChatComposerPickerPanel> createState() =>
      _ChatComposerPickerPanelState();
}

class _ChatComposerPickerPanelState extends State<ChatComposerPickerPanel> {
  late Widget _pickerContent;
  bool _emojiPickerInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pickerContent = _buildPickerContent();
  }

  @override
  void didUpdateWidget(covariant ChatComposerPickerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pickerHeight != widget.pickerHeight ||
        oldWidget.isVisible != widget.isVisible ||
        oldWidget.showEmojiPicker != widget.showEmojiPicker ||
        oldWidget.textController != widget.textController ||
        oldWidget.onStickerSelected != widget.onStickerSelected) {
      _pickerContent = _buildPickerContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final panelHeight = math.max(
      widget.keyboardHeight,
      widget.reservePickerSpace ? widget.pickerHeight : 0.0,
    );

    return SizedBox(
      height: panelHeight,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: widget.pickerHeight,
        maxHeight: widget.pickerHeight,
        child: _pickerContent,
      ),
    );
  }

  Widget _buildPickerContent() {
    _emojiPickerInitialized |= widget.isVisible && widget.showEmojiPicker;
    return TickerMode(
      enabled: widget.isVisible,
      child: RepaintBoundary(
        child: Visibility(
          visible: widget.isVisible,
          maintainState: true,
          maintainAnimation: true,
          child: SizedBox(
            key: const ValueKey('composer-picker-panel-content'),
            height: widget.pickerHeight,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: IndexedStack(
                index: widget.showEmojiPicker ? 0 : 1,
                children: [
                  if (_emojiPickerInitialized)
                    TickerMode(
                      enabled: widget.isVisible && widget.showEmojiPicker,
                      child: EmojiPicker(
                        key: const ValueKey('inline-emoji-picker'),
                        textEditingController: widget.textController,
                        config: Config(
                          height: null,
                          locale: Localizations.localeOf(context),
                          checkPlatformCompatibility: true,
                          categoryViewConfig: const CategoryViewConfig(
                            categoryIcons: CategoryIcons(),
                          ),
                          bottomActionBarConfig: const BottomActionBarConfig(
                            enabled: false,
                          ),
                          emojiViewConfig: const EmojiViewConfig(
                            columns: 7,
                            emojiSizeMax: 28,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  if (widget.isVisible && !widget.showEmojiPicker)
                    KeyedSubtree(
                      key: const ValueKey('inline-sticker-picker'),
                      child: ChatStickerPicker(
                        onStickerSelected: widget.onStickerSelected,
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

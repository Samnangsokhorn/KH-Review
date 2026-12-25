import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/services/chat_recent_emoji_service.dart';
import 'package:travel_project/features/auth/auth.dart';

class EmojiMenu extends StatefulWidget {
  static const defaultQuickEmojis = ['👍', '❤️', '😂', '😮', '😢', '😡', '👎'];
  static const _compactEmojiCount = 6;
  static const _compactScreenWidth = 400.0;

  const EmojiMenu({
    super.key,
    required this.pickerExpandDuration,
    required this.pickerCollapseDuration,
    required this.pickerMotionCurve,
    required this.quickEmojiRowKey,
    required this.hideOverlay,
    required this.showFullEmojiPicker,
    required this.toggleEmojiPicker,
    required this.isMine,
    required this.connectorOnTop,
    required this.connectorLeadingEdgeDistance,
    this.quickEmojiRowWidth,
    required this.emojiPickerHeight,
    required this.onEmojiSelected,
  });

  final Duration pickerExpandDuration;
  final Duration pickerCollapseDuration;
  final Curve pickerMotionCurve;
  final Key quickEmojiRowKey;
  final VoidCallback hideOverlay;
  final bool showFullEmojiPicker;
  final VoidCallback toggleEmojiPicker;
  final bool isMine;
  final bool connectorOnTop;
  final double connectorLeadingEdgeDistance;
  final double? quickEmojiRowWidth;
  final double emojiPickerHeight;
  final ValueChanged<String> onEmojiSelected;

  @override
  State<EmojiMenu> createState() => _EmojiMenuState();
}

class _EmojiMenuState extends State<EmojiMenu> {
  List<String> _quickEmojis = EmojiMenu.defaultQuickEmojis;

  @override
  void initState() {
    super.initState();
    final cachedEmojis = ChatRecentEmojiService.cachedEmojis;
    if (cachedEmojis == null) {
      unawaited(_loadRecentEmojis());
    } else {
      _quickEmojis = _mergeWithDefaults(cachedEmojis);
    }
  }

  Future<void> _loadRecentEmojis() async {
    final recentEmojis = await ChatRecentEmojiService.load();
    if (!mounted) return;

    setState(() => _quickEmojis = _mergeWithDefaults(recentEmojis));
  }

  List<String> _mergeWithDefaults(List<String> recentEmojis) => <String>{
    ...recentEmojis,
    ...EmojiMenu.defaultQuickEmojis,
  }.take(EmojiMenu.defaultQuickEmojis.length).toList(growable: false);

  void _selectEmoji(String emoji) {
    unawaited(ChatRecentEmojiService.promote(emoji));
    widget.onEmojiSelected(emoji);
    widget.hideOverlay();
  }

  @override
  Widget build(BuildContext context) {
    final menuColor = Theme.of(context).cardColor;
    final isCompactScreen =
        MediaQuery.sizeOf(context).width < EmojiMenu._compactScreenWidth;
    final visibleEmojis = isCompactScreen
        ? _quickEmojis.take(EmojiMenu._compactEmojiCount)
        : _quickEmojis;

    return Padding(
      padding: const .symmetric(horizontal: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _BubbleConnector(
            color: menuColor,
            isMine: widget.isMine,
            onTop: widget.connectorOnTop,
            leadingEdgeDistance: widget.connectorLeadingEdgeDistance,
            menuWidth: widget.quickEmojiRowWidth == null
                ? null
                : widget.quickEmojiRowWidth! + 12,
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 28, end: widget.showFullEmojiPicker ? 24 : 28),
            duration: widget.showFullEmojiPicker
                ? widget.pickerExpandDuration
                : widget.pickerCollapseDuration,
            curve: widget.pickerMotionCurve,
            builder: (context, radius, child) => Material(
              color: menuColor,
              elevation: 0,
              borderRadius: BorderRadius.circular(radius),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
            child: AnimatedSize(
              duration: widget.pickerExpandDuration,
              reverseDuration: widget.pickerCollapseDuration,
              curve: widget.pickerMotionCurve,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const .symmetric(horizontal: 6),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        key: widget.quickEmojiRowKey,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...visibleEmojis.map((emoji) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => _selectEmoji(emoji),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                child: AppText(text: emoji, fontSize: 22),
                              ),
                            );
                          }),

                          const Gap(6),

                          GestureDetector(
                            // tooltip: showFullEmojiPicker
                            //     ? 'Hide emojis'
                            //     : 'More reactions',
                            onTap: widget.toggleEmojiPicker,

                            child: AnimatedRotation(
                              turns: widget.showFullEmojiPicker ? 0.5 : 0,
                              duration: widget.showFullEmojiPicker
                                  ? widget.pickerExpandDuration
                                  : widget.pickerCollapseDuration,
                              curve: widget.pickerMotionCurve,
                              child: Container(
                                height: 32,
                                width: 32,
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.color
                                      ?.withValues(alpha: 0.05),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  widget.showFullEmojiPicker
                                      ? Icons.close
                                      : Icons.add,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (widget.showFullEmojiPicker)
                      SizedBox(
                        width: widget.quickEmojiRowWidth,
                        height: widget.emojiPickerHeight,
                        child: EmojiPicker(
                          onEmojiSelected: (category, emoji) {
                            _selectEmoji(emoji.emoji);
                          },
                          config: Config(
                            height: null,
                            locale: Localizations.localeOf(context),
                            checkPlatformCompatibility: true,
                            categoryViewConfig: const CategoryViewConfig(
                              categoryIcons: CategoryIcons(),
                            ),
                            bottomActionBarConfig: BottomActionBarConfig(
                              enabled: false,
                            ),
                            emojiViewConfig: const EmojiViewConfig(
                              columns: 7,
                              horizontalSpacing: 8,
                              verticalSpacing: 8,
                              emojiSizeMax: 28,
                              gridPadding: EdgeInsets.all(8),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleConnector extends StatelessWidget {
  const _BubbleConnector({
    required this.color,
    required this.isMine,
    required this.onTop,
    required this.leadingEdgeDistance,
    required this.menuWidth,
  });

  final Color color;
  final bool isMine;

  final bool onTop;
  final double leadingEdgeDistance;
  final double? menuWidth;

  @override
  Widget build(BuildContext context) {
    final maximumDistance = menuWidth == null
        ? double.infinity
        : menuWidth! * 0.9;
    final effectiveDistance = leadingEdgeDistance.clamp(0.0, maximumDistance);
    final connectorInset = isMine
        ? (effectiveDistance - 16).clamp(0.0, double.infinity)
        : (effectiveDistance - 13).clamp(0.0, double.infinity);

    return Positioned(
      top: onTop ? -14 : null,
      bottom: onTop ? null : -14,

      left: isMine ? null : connectorInset,
      right: isMine ? connectorInset : null,

      child: SizedBox(
        width: 24,
        height: 21,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: onTop ? 9 : 0,
              left: isMine ? 9 : 0,
              child: _ConnectorDot(size: 12, color: color),
            ),

            Positioned(
              top: onTop ? 0 : 14,
              left: isMine ? 2 : 15,
              child: _ConnectorDot(size: 4, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectorDot extends StatelessWidget {
  const _ConnectorDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: SizedBox.square(dimension: size),
    );
  }
}

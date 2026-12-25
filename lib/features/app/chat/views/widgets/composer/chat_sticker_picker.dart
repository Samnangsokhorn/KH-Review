import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:travel_project/features/app/chat/models/chat_sticker.dart';
import 'package:travel_project/features/app/chat/services/chat_recent_sticker_service.dart';
import 'package:travel_project/features/app/home/home.dart';

const _stickerPackOne = <ChatSticker>[
  ChatSticker(
    emoji: '👋',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f44b/512.webp',
  ),
  ChatSticker(
    emoji: '😂',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f602/512.webp',
  ),
  ChatSticker(
    emoji: '😍',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f60d/512.webp',
  ),
  ChatSticker(
    emoji: '🥳',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f973/512.webp',
  ),
  ChatSticker(
    emoji: '😎',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f60e/512.webp',
  ),
  ChatSticker(
    emoji: '🤔',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f914/512.webp',
  ),
];

const _stickerPackTwo = <ChatSticker>[
  ChatSticker(
    emoji: '😭',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f62d/512.webp',
  ),
  ChatSticker(
    emoji: '😡',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f621/512.webp',
  ),
  ChatSticker(
    emoji: '👍',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f44d/512.webp',
  ),
  ChatSticker(
    emoji: '👏',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f44f/512.webp',
  ),
  ChatSticker(
    emoji: '🙏',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f64f/512.webp',
  ),
  ChatSticker(
    emoji: '🔥',
    url: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f525/512.webp',
  ),
];

const _stickerPacks = <_StickerPack>[
  _StickerPack(
    id: 'sticker-pack-1',
    title: 'Sticker pack 1',
    stickers: _stickerPackOne,
  ),
  _StickerPack(
    id: 'sticker-pack-2',
    title: 'Sticker pack 2',
    stickers: _stickerPackTwo,
  ),
];

class _StickerPack {
  const _StickerPack({
    required this.id,
    required this.title,
    required this.stickers,
  });

  final String id;
  final String title;
  final List<ChatSticker> stickers;
}

class ChatStickerPicker extends StatefulWidget {
  const ChatStickerPicker({super.key, required this.onStickerSelected});

  final ValueChanged<ChatSticker> onStickerSelected;

  @override
  State<ChatStickerPicker> createState() => _ChatStickerPickerState();
}

class _ChatStickerPickerState extends State<ChatStickerPicker> {
  static const _recentPackId = 'recent';

  List<ChatSticker> _recentStickers = const [];
  String _selectedPackId = _stickerPacks.first.id;

  @override
  void initState() {
    super.initState();
    unawaited(_loadRecentStickers());
  }

  Future<void> _loadRecentStickers() async {
    final recentStickers = await ChatRecentStickerService.load();
    if (!mounted) return;
    setState(() => _recentStickers = recentStickers);
  }

  void _sendSticker(ChatSticker sticker) {
    widget.onStickerSelected(sticker);
    setState(() {
      _recentStickers = <ChatSticker>[
        sticker,
        ..._recentStickers.where((recent) => recent.url != sticker.url),
      ].take(ChatRecentStickerService.maximumRecentStickers).toList();
    });
  }

  List<ChatSticker> get _selectedStickers {
    if (_selectedPackId == _recentPackId && _recentStickers.isNotEmpty) {
      return _recentStickers;
    }

    return _stickerPacks
        .firstWhere(
          (pack) => pack.id == _selectedPackId,
          orElse: () => _stickerPacks.first,
        )
        .stickers;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      key: const ValueKey('chat-sticker-sheet'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              _StickerPackBar(
                packs: _stickerPacks,
                showRecent: _recentStickers.isNotEmpty,
                selectedPackId: _selectedPackId,
                onSelected: (packId) {
                  setState(() => _selectedPackId = packId);
                },
              ),
              Expanded(
                child: CustomScrollView(
                  key: PageStorageKey(
                    'chat-inline-sticker-picker-$_selectedPackId',
                  ),
                  slivers: [
                    _StickerGrid(
                      stickers: _selectedStickers,
                      onSelected: _sendSticker,
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.paddingOf(context).bottom + 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StickerPackBar extends StatelessWidget {
  const _StickerPackBar({
    required this.packs,
    required this.showRecent,
    required this.selectedPackId,
    required this.onSelected,
  });

  final List<_StickerPack> packs;
  final bool showRecent;
  final String selectedPackId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.55),
          ),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          scrollDirection: Axis.horizontal,
          children: [
            if (showRecent)
              _StickerPackTab(
                key: const ValueKey('recent-sticker-pack-tab'),
                label: LocaleKeys.recentStickers.tr,
                selected:
                    selectedPackId == _ChatStickerPickerState._recentPackId,
                onTap: () => onSelected(_ChatStickerPickerState._recentPackId),
                child: const Icon(Icons.access_time_rounded, size: 30),
              ),
            for (final pack in packs)
              _StickerPackTab(
                label: pack.title,
                selected: selectedPackId == pack.id,
                onTap: () => onSelected(pack.id),
                child: CustomCachedImage(
                  image: pack.stickers.first.url,
                  animatePlaceholder: false,
                  fit: BoxFit.contain,
                  memCacheWidth: 96,
                  memCacheHeight: 96,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StickerPackTab extends StatelessWidget {
  const _StickerPackTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            width: 62,
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const .only(bottom: 8.0),
                  child: IconTheme(
                    data: IconThemeData(
                      color: selected
                          ? primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    child: child,
                  ),
                ),
                AnimatedAlign(
                  duration: const Duration(milliseconds: 140),
                  curve: Curves.easeOut,
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: selected ? 48 : 0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StickerGrid extends StatelessWidget {
  const _StickerGrid({required this.stickers, required this.onSelected});

  final List<ChatSticker> stickers;
  final ValueChanged<ChatSticker> onSelected;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      sliver: SliverGrid.builder(
        key: const ValueKey('chat-sticker-grid'),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: stickers.length,
        itemBuilder: (context, index) {
          final sticker = stickers[index];
          return Semantics(
            button: true,
            label: 'Send ${sticker.emoji} sticker',
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelected(sticker),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: CustomCachedImage(
                  image: sticker.url,
                  animatePlaceholder: false,
                  fit: BoxFit.contain,
                  memCacheWidth: 256,
                  memCacheHeight: 256,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

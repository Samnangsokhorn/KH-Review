import 'package:flutter/material.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';

class ChatForwardDestination {
  const ChatForwardDestination({
    required this.id,
    required this.name,
    required this.initials,
    required this.color,
    this.icon,
  });

  final String id;
  final String name;
  final String initials;
  final Color color;
  final IconData? icon;
}

class ChatForwardSelection {
  const ChatForwardSelection(this.destinations);

  final List<ChatForwardDestination> destinations;
}

const chatForwardDestinations = [
  ChatForwardDestination(
    id: 'saved-messages',
    name: 'Saved Messages',
    initials: 'SM',
    color: Color(0xFF2481CC),
    icon: Icons.bookmark_rounded,
  ),
  ChatForwardDestination(
    id: 'conversation-1',
    name: 'សណ្ឋាគារ G Mekong Hotel',
    initials: 'GM',
    color: Color(0xFF3978C7),
    icon: Icons.hotel_rounded,
  ),
  ChatForwardDestination(
    id: 'best-coffee',
    name: 'Best Coffee & Bakery',
    initials: 'BC',
    color: Color(0xFF47372E),
    icon: Icons.local_cafe_rounded,
  ),
  ChatForwardDestination(
    id: 'travel-buddies',
    name: 'Travel Buddies',
    initials: 'TB',
    color: Color(0xFF6D4BC3),
    icon: Icons.flight_takeoff_rounded,
  ),
  ChatForwardDestination(
    id: 'family',
    name: 'Family',
    initials: 'FA',
    color: Color(0xFFE87942),
    icon: Icons.group_rounded,
  ),
  ChatForwardDestination(
    id: 'sovanna',
    name: 'Sovanna',
    initials: 'SO',
    color: Color(0xFF258B74),
  ),
];

Future<ChatForwardSelection?> showChatForwardMessageSheet(
  BuildContext context,
) {
  return showModalBottomSheet<ChatForwardSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.52),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.94,
      child: const ChatForwardMessageSheet(),
    ),
  );
}

class ChatForwardMessageSheet extends StatefulWidget {
  const ChatForwardMessageSheet({
    super.key,
    this.destinations = chatForwardDestinations,
  });

  final List<ChatForwardDestination> destinations;

  @override
  State<ChatForwardMessageSheet> createState() =>
      _ChatForwardMessageSheetState();
}

class _ChatForwardMessageSheetState extends State<ChatForwardMessageSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _selectionMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ChatForwardDestination> get _visibleDestinations {
    final query = _searchController.text.trim().toLowerCase();
    return widget.destinations
        .where(
          (destination) =>
              query.isEmpty || destination.name.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  List<ChatForwardDestination> get _selectedDestinations => widget.destinations
      .where((destination) => _selectedIds.contains(destination.id))
      .toList(growable: false);

  void _toggleSelectionMode() {
    setState(() {
      _selectionMode = !_selectionMode;
      if (!_selectionMode) _selectedIds.clear();
    });
  }

  void _handleDestination(ChatForwardDestination destination) {
    if (!_selectionMode) {
      Navigator.of(context).pop(ChatForwardSelection([destination]));
      return;
    }

    setState(() {
      if (!_selectedIds.add(destination.id)) {
        _selectedIds.remove(destination.id);
      }
    });
  }

  void _sendSelection() {
    final selected = _selectedDestinations;
    if (selected.isEmpty) return;
    Navigator.of(context).pop(ChatForwardSelection(selected));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleDestinations = _visibleDestinations;
    final selectedCount = _selectedIds.length;

    return Material(
      key: const ValueKey('forward-message-sheet'),
      color: colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ChatBlurryBackground(
            key: const ValueKey('forward-message-blurry-header'),
            blurSigma: 18,
            tint: colorScheme.surface.withValues(alpha: 0.74),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        key: const ValueKey('close-forward-message-sheet'),
                        tooltip: 'Close',
                        onPressed: Navigator.of(context).pop,
                        icon: const Icon(Icons.close_rounded, size: 27),
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(52),
                          maximumSize: const Size.square(52),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Forward',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FilledButton.tonal(
                        key: const ValueKey('toggle-forward-selection'),
                        onPressed: _toggleSelectionMode,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(78, 48),
                        ),
                        child: Text(_selectionMode ? 'Cancel' : 'Select'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    key: const ValueKey('forward-destination-search'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      hintText: 'Search',
                      isDense: true,
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.82,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, size: 25),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
              ],
            ),
          ),
          Expanded(
            child: visibleDestinations.isEmpty
                ? Center(
                    child: Text(
                      'No chats found',
                      style: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : ListView.separated(
                    key: const ValueKey('forward-destinations-list'),
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: visibleDestinations.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 84),
                    itemBuilder: (context, index) {
                      final destination = visibleDestinations[index];
                      return _DestinationRow(
                        destination: destination,
                        selectionMode: _selectionMode,
                        selected: _selectedIds.contains(destination.id),
                        onTap: () => _handleDestination(destination),
                      );
                    },
                  ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: !_selectionMode
                ? const SizedBox.shrink()
                : ChatBlurryBackground(
                    key: const ValueKey('forward-selection-footer'),
                    blurSigma: 16,
                    tint: colorScheme.surface.withValues(alpha: 0.72),
                    child: SafeArea(
                      top: false,
                      minimum: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const ValueKey('send-forward-message'),
                          onPressed: selectedCount == 0 ? null : _sendSelection,
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            selectedCount == 0
                                ? 'Select chats'
                                : 'Send to $selectedCount ${selectedCount == 1 ? 'chat' : 'chats'}',
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.destination,
    required this.selectionMode,
    required this.selected,
    required this.onTap,
  });

  final ChatForwardDestination destination;
  final bool selectionMode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      key: ValueKey('forward-destination-${destination.id}'),
      onTap: onTap,
      child: SizedBox(
        height: 74,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: destination.color,
                ),
                child: destination.icon == null
                    ? Center(
                        child: Text(
                          destination.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : Icon(destination.icon, color: Colors.white, size: 25),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  destination.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selectionMode)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 25,
                  height: 25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? colorScheme.primary : Colors.transparent,
                    border: Border.all(
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: colorScheme.onPrimary,
                        )
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

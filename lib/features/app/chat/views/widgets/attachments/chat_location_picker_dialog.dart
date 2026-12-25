import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/view_models/chat_map_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_map.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/locale/locale_key.dart';

class ChatLocationPickerDialog extends StatefulWidget {
  const ChatLocationPickerDialog({super.key});

  @override
  State<ChatLocationPickerDialog> createState() =>
      _ChatLocationPickerDialogState();
}

class _ChatLocationPickerDialogState extends State<ChatLocationPickerDialog> {
  static const double _headerHeight = 62;
  static const double _searchAreaHeight = 64;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _focusDismissTimer;
  bool _isSearchVisible = false;
  Animation<double>? _routeAnimation;
  bool _mountMap = false;

  @override
  void initState() {
    super.initState();

    _searchFocusNode.addListener(_handleSearchFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final animation = ModalRoute.of(context)?.animation;

    if (identical(_routeAnimation, animation)) return;

    _routeAnimation?.removeStatusListener(_handleRouteAnimation);

    _routeAnimation = animation;

    if (animation == null || animation.status == AnimationStatus.completed) {
      _mountMap = true;
    } else {
      animation.addStatusListener(_handleRouteAnimation);
    }
  }

  void _handleRouteAnimation(AnimationStatus status) {
    if (status != AnimationStatus.completed || _mountMap || !mounted) {
      return;
    }

    setState(() {
      _mountMap = true;
    });
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_handleRouteAnimation);

    _focusDismissTimer?.cancel();
    _searchFocusNode.removeListener(_handleSearchFocusChanged);

    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();

    super.dispose();
  }

  void _handleSearchFocusChanged() {
    _focusDismissTimer?.cancel();
    if (_searchFocusNode.hasFocus) return;

    _focusDismissTimer = Timer(const Duration(milliseconds: 150), _hideSearch);
  }

  void _showSearch() {
    _focusDismissTimer?.cancel();
    if (!_isSearchVisible) setState(() => _isSearchVisible = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _hideSearch() {
    if (!mounted) return;
    _searchController.clear();
    Get.find<ChatMapController>().searchPlaces('');
    if (_isSearchVisible) setState(() => _isSearchVisible = false);
  }

  // @override
  // void dispose() {
  //   _focusDismissTimer?.cancel();
  //   _searchFocusNode.removeListener(_handleSearchFocusChanged);
  //   _scrollController.dispose();
  //   _searchController.dispose();
  //   _searchFocusNode.dispose();
  //   super.dispose();
  // }

  Future<void> _selectSearchResult(ChatLocation result) async {
    _focusDismissTimer?.cancel();
    _searchController.clear();
    _searchFocusNode.unfocus();
    if (mounted) setState(() => _isSearchVisible = false);
    await Get.find<ChatMapController>().selectSearchResult(result);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: ChatMap(
              scrollController: _scrollController,
              onExpandedChanged: (_) {},
            ),
          ),

          // Positioned(
          //   top: 0,
          //   left: 0,
          //   right: 0,
          //   height: _headerHeight,
          //   child: ClipRect(
          //     child: BackdropFilter(
          //       filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          //       child: ColoredBox(
          //         color: Theme.of(
          //           context,
          //         ).colorScheme.surface.withValues(alpha: 0.28),
          //         child: Column(
          //           children: [
          //             const BottomSheetIndicator(),
          //             Expanded(
          //               child: _LocationPickerHeader(
          //                 onSearch: _showSearch,
          //                 onClose: () => Navigator.of(context).pop(),
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _headerHeight,
            child: ChatBlurryBackground(
              borderRadius: .vertical(top: .circular(24)),
              child: ColoredBox(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.28),
                child: Column(
                  children: [
                    const BottomSheetIndicator(),
                    Expanded(
                      child: _LocationPickerHeader(
                        onSearch: _showSearch,
                        onClose: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: _headerHeight,
            left: 0,
            right: 0,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) => SizeTransition(
                sizeFactor: animation,
                alignment: Alignment.topCenter,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: _isSearchVisible
                  ? Padding(
                      key: const ValueKey('chat-map-search-field'),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (context, value, _) {
                          return TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            textInputAction: TextInputAction.search,
                            onChanged:
                                Get.find<ChatMapController>().searchPlaces,
                            decoration: InputDecoration(
                              hintText: LocaleKeys.searchPlaces.tr,
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: value.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () {
                                        _searchController.clear();
                                        Get.find<ChatMapController>()
                                            .searchPlaces('');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                              filled: true,
                              fillColor: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                  width: 1.4,
                                ),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : const SizedBox.shrink(
                      key: ValueKey('chat-map-search-hidden'),
                    ),
            ),
          ),
          GetBuilder<ChatMapController>(
            id: ChatMapController.searchPlacesTag,
            builder: (mapController) {
              if (mapController.searchQuery.isEmpty) {
                return const SizedBox.shrink();
              }

              return Positioned(
                top: _headerHeight + (_isSearchVisible ? _searchAreaHeight : 0),
                left: 16,
                right: 16,
                child: _SearchResultsCard(
                  controller: mapController,
                  onSelected: (result) {
                    unawaited(_selectSearchResult(result));
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LocationPickerHeader extends StatelessWidget {
  const _LocationPickerHeader({required this.onSearch, required this.onClose});

  final VoidCallback onSearch;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Close location picker',
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded),
        ),
        const Expanded(
          child: Center(
            child: AppText(
              text: LocaleKeys.location,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              enableResponsive: false,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Search places',
          onPressed: onSearch,
          icon: const Icon(Icons.search_rounded),
        ),
      ],
    );
  }
}

class _SearchResultsCard extends StatelessWidget {
  const _SearchResultsCard({
    required this.controller,
    required this.onSelected,
  });

  final ChatMapController controller;
  final ValueChanged<ChatLocation> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (controller.isSearchingPlaces && controller.searchResults.isEmpty) {
      content = const SizedBox(
        height: 72,
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (controller.searchPlacesError != null) {
      content = Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          controller.searchPlacesError!,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    } else if (controller.searchResults.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.all(18),
        child: AppText(
          text: LocaleKeys.noPlacesFound,
          textAlign: TextAlign.center,
        ),
      );
    } else {
      content = ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 280),
        child: ListView.separated(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: controller.searchResults.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 52),
          itemBuilder: (context, index) {
            final result = controller.searchResults[index];
            return ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(
                result.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: result.address == null
                  ? null
                  : Text(
                      result.address!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              onTap: () => onSelected(result),
            );
          },
        ),
      );
    }

    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

// class _SendLocationButton extends GetView<ChatMapController> {
//   const _SendLocationButton();

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<ChatMapController>(
//       id: ChatMapController.selectedLocationTag,
//       builder: (mapController) {
//         final location = mapController.selectedChatLocation;

//         return SafeArea(
//           top: false,
//           minimum: const EdgeInsets.fromLTRB(16, 10, 16, 10),
//           child: SizedBox(
//             width: double.infinity,
//             child: OneColorButton(
//               height: 48,
//               radius: 100,
//               bgColor: AppColors.primary,
//               onTap: location == null
//                   ? null
//                   : () => Navigator.of(context).pop(location),
//               child: const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.send_rounded, color: AppColors.white, size: 20),
//                   SizedBox(width: 8),
//                   TextWidget(
//                     text: 'Send location',
//                     color: AppColors.white,
//                     fontWeight: FontWeight.w600,
//                     enableResponsive: false,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/chat_asset_picker_result.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/chat/views/screens/chat_image_editor_screen.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_asset_picker_media_grid.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_asset_picker_selection_bar.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_asset_tile.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_file_source_chooser.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_picker_access_state.dart';
import 'package:travel_project/features/moment/models/custom_album_model.dart';
import 'package:travel_project/features/moment/models/custom_asset_model.dart';
import 'package:travel_project/core/widgets/loader/app_refresh_indicator.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/chat_attachment_type.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatAssetPickerView extends GetView<ChatAssetPickerController> {
  const ChatAssetPickerView({
    super.key,
    required this.scrollController,
    this.onAssetsSelected,
  });

  final ScrollController scrollController;
  final ValueChanged<ChatAssetPickerResult>? onAssetsSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor.withValues(alpha: 0.95),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _SheetDragRegion(
            scrollController: scrollController,
            child: Column(
              children: [
                const BottomSheetIndicator(),
                _PickerHeader(controller: controller),
              ],
            ),
          ),
          Obx(
            () =>
                controller.attachmentType.value == ChatAttachmentType.media &&
                    !controller.usesNativeMediaPicker &&
                    controller.hasLimitedAccess.value
                ? _LimitedAccessBanner(controller: controller)
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Stack(
              children: [
                _PickerBody(scrollController: scrollController),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: ChatAssetPickerSelectionBar(
                    onAssetsSelected: onAssetsSelected,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetDragRegion extends StatefulWidget {
  const _SheetDragRegion({required this.scrollController, required this.child});

  final ScrollController scrollController;
  final Widget child;

  @override
  State<_SheetDragRegion> createState() => _SheetDragRegionState();
}

class _SheetDragRegionState extends State<_SheetDragRegion> {
  Drag? _drag;

  void _cancelDrag() {
    _drag = null;
  }

  void _handleDragStart(DragStartDetails details) {
    if (!widget.scrollController.hasClients) return;

    _drag?.cancel();
    _drag = widget.scrollController.position.drag(details, _cancelDrag);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    _drag?.update(details);
  }

  void _handleDragEnd(DragEndDetails details) {
    _drag?.end(details);
    _drag = null;
  }

  void _handleDragCancel() {
    _drag?.cancel();
    _drag = null;
  }

  @override
  void dispose() {
    _drag?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      onVerticalDragCancel: _handleDragCancel,
      child: widget.child,
    );
  }
}

class _PickerHeader extends StatelessWidget {
  const _PickerHeader({required this.controller});

  final ChatAssetPickerController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // IconButton(
          //   tooltip: 'Close',
          //   onPressed: () => Navigator.of(context).pop(),
          //   icon: const Icon(Icons.close_rounded),
          // ),
          // const SizedBox(width: 40),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const .all(6),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded, size: 22),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Center(
              child: Obx(() {
                final album = controller.selectedAlbum.value;
                if (controller.attachmentType.value ==
                    ChatAttachmentType.file) {
                  return AppText(
                    text: LocaleKeys.file,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    enableResponsive: false,
                  );
                }
                if (controller.usesNativeMediaPicker) {
                  return AppText(
                    text: LocaleKeys.photosAndVideos,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    enableResponsive: false,
                  );
                }
                return PopupMenuButton<CustomAlbumModel>(
                  enabled: controller.albums.isNotEmpty,
                  onSelected: controller.changeAlbum,
                  position: PopupMenuPosition.under,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  itemBuilder: (context) => controller.albums
                      .map(
                        (item) => PopupMenuItem(
                          value: item,
                          child: Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  text: item.title,
                                  maxLine: 1,
                                  enableResponsive: false,
                                ),
                              ),
                              const SizedBox(width: 16),
                              AppText(
                                text: '${item.count}',
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                enableResponsive: false,
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: AppText(
                          text: album?.title ?? LocaleKeys.photosAndVideos,
                          maxLine: 1,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          enableResponsive: false,
                        ),
                      ),
                      const SizedBox(width: 4),
                      SvgWidget(
                        svg: AssetSVG.arrowDown,
                        width: 19,
                        color: Theme.of(context).textTheme.displayMedium?.color,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitedAccessBanner extends StatelessWidget {
  const _LimitedAccessBanner({required this.controller});

  final ChatAssetPickerController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          const Expanded(
            child: AppText(
              text: LocaleKeys.onlySelectedPhotosAvailable,
              fontSize: 13,
              enableResponsive: false,
            ),
          ),
          TextButton(
            onPressed: controller.manageLimitedAccess,
            child: AppText(
              text: LocaleKeys.manage,
              color: AppColors.primary,
              enableResponsive: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerBody extends GetView<ChatAssetPickerController> {
  const _PickerBody({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.attachmentType.value == ChatAttachmentType.file) {
        return ChatFileSourceChooser(scrollController: scrollController);
      }

      if (controller.usesNativeMediaPicker) {
        return _NativeMediaPickerBody(
          scrollController: scrollController,
          controller: controller,
        );
      }

      if (controller.isLoading.value && controller.assets.isEmpty) {
        return ChatAssetPickerLoadingGrid(scrollController: scrollController);
      }

      if (controller.permissionDenied.value) {
        return ScrollableChatPickerAccessState(
          scrollController: scrollController,
          child: ChatPickerAccessState(
            icon: Icons.photo_library_outlined,
            title: LocaleKeys.allowPhotoAccess,
            description: LocaleKeys.choosePhotosAndVideos,
            actionLabel: LocaleKeys.openSettings,
            onAction: controller.openSettings,
            secondaryLabel: LocaleKeys.tryAgain,
            onSecondaryAction: controller.retry,
          ),
        );
      }

      if (controller.errorMessage.value != null && controller.assets.isEmpty) {
        return ScrollableChatPickerAccessState(
          scrollController: scrollController,
          child: ChatPickerAccessState(
            icon: Icons.broken_image_outlined,
            title: LocaleKeys.unableToLoadMedia.tr,
            description: controller.errorMessage.value!,
            actionLabel: LocaleKeys.tryAgain,
            onAction: controller.retry,
          ),
        );
      }

      if (controller.assets.isEmpty) {
        return ScrollableChatPickerAccessState(
          scrollController: scrollController,
          child: ChatPickerAccessState(
            icon: Icons.photo_outlined,
            title: LocaleKeys.noPhotosAndVideos.tr,
            description: LocaleKeys.mediaFromAlbumWillAppearHere.tr,
            actionLabel: LocaleKeys.refresh,
            onAction: controller.reloadAssets,
          ),
        );
      }

      final loadingItemCount = controller.isLoadingMore.value
          ? ChatAssetPickerLoadingGrid.loadMoreItemCount
          : 0;

      final mediaItemCount = controller.assets.length + 1;

      return AppRefreshIndicator(
        onRefresh: controller.reloadAssets,
        offsetToArmed: 80,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 600) controller.loadMore();
            return false;
          },
          child: GridView.builder(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 82),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 3,
              mainAxisSpacing: 3,
            ),
            itemCount: mediaItemCount + loadingItemCount,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const ChatAssetPickerCameraTile();
              }

              final assetIndex = index - 1;

              if (assetIndex < controller.assets.length) {
                return _AssetTile(asset: controller.assets[assetIndex]);
              }

              return const ChatAssetPickerShimmerTile();
            },
          ),
        ),
      );
    });
  }
}

class _NativeMediaPickerBody extends StatelessWidget {
  const _NativeMediaPickerBody({
    required this.scrollController,
    required this.controller,
  });

  final ScrollController scrollController;
  final ChatAssetPickerController controller;

  Future<void> _pickMedia(BuildContext context) async {
    final media = await controller.pickNativeMedia();
    if (!context.mounted || media.isEmpty) return;

    Navigator.of(context).pop(ChatAssetPickerResult(localMedia: media));
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Obx(() {
                final isPicking = controller.isPickingNativeMedia.value;
                final error = controller.nativeMediaError.value;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.photo_library_outlined,
                      size: 52,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    const AppText(
                      text: LocaleKeys.choosePhotosAndVideos,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      textAlign: TextAlign.center,
                      enableResponsive: false,
                      enableElipsis: false,
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      text: error ?? LocaleKeys.selectUpTo10ImagesOrVideos.tr,
                      color: error == null
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.error,
                      textAlign: TextAlign.center,
                      maxLine: 3,
                      enableResponsive: false,
                      enableElipsis: false,
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: isPicking ? null : () => _pickMedia(context),
                      icon: isPicking
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_photo_alternate_outlined),
                      label: AppText(
                        text: isPicking
                            ? LocaleKeys.openingGallery
                            : LocaleKeys.openGallery,
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                        enableResponsive: false,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _AssetTile extends GetView<ChatAssetPickerController> {
  const _AssetTile({required this.asset});

  final CustomAssetModel asset;

  Future<void> _openEditor(
    BuildContext context,
    ChatAssetPickerController controller,
    CustomAssetModel asset,
  ) async {
    if (asset.assetEntity.type == .video) {
      controller.toggleSelection(asset);
      return;
    }

    final editedAsset = await Navigator.of(context).push<CustomAssetModel>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ChatImageEditorScreen(asset: asset),
      ),
    );

    if (editedAsset != null) controller.applyEditedAsset(editedAsset);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatAssetPickerController>(
      id: ChatAssetPickerController.assetTileUpdateId(asset.id),
      builder: (controller) {
        final selected = controller.isSelected(asset);
        final number = controller.selectionNumber(asset);

        return ChatAssetTile(
          asset: asset,
          isSelected: selected,
          selectedNumber: number,
          onTap: () => _openEditor(context, controller, asset),
          onSelectionTap: () => controller.toggleSelection(asset),
        );
      },
    );
  }
}

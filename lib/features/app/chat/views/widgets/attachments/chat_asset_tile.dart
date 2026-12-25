import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:travel_project/features/moment/models/custom_asset_model.dart';
import 'package:travel_project/core/utils/extension/duration_extension.dart';

class ChatAssetTile extends StatelessWidget {
  const ChatAssetTile({
    super.key,
    required this.asset,
    required this.isSelected,
    required this.onTap,
    required this.onSelectionTap,
    this.selectedNumber,
  });

  final CustomAssetModel asset;
  final bool isSelected;
  final int? selectedNumber;
  final VoidCallback onTap;
  final VoidCallback onSelectionTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(6)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (asset.croppedFile != null && asset.assetEntity.type == .image)
              Image.file(asset.croppedFile!, fit: BoxFit.cover, cacheWidth: 480)
            else
              AssetEntityImage(
                asset.assetEntity,
                fit: BoxFit.cover,
                isOriginal: false,
                thumbnailSize: const ThumbnailSize(240, 240),
              ),
            if (asset.assetEntity.type == .video)
              Positioned(
                left: 6,
                bottom: 5,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.videocam_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      asset.assetEntity.videoDuration.formattedTime,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 3)],
                      ),
                    ),
                  ],
                ),
              ),

            if (isSelected)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    color: Theme.of(
                      context,
                    ).textTheme.displayMedium?.color?.withValues(alpha: 0.3),
                  ),
                ),
              ),

            Positioned(
              right: 8,
              top: 8,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSelectionTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                    border: isSelected
                        ? null
                        : Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: selectedNumber == null
                      ? null
                      : Center(
                          child: Text(
                            '$selectedNumber',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            // if (isSelected)
            //   IgnorePointer(
            //     child: DecoratedBox(
            //       decoration: BoxDecoration(
            //         border: Border.all(
            //           color: Theme.of(context).colorScheme.primary,
            //           width: 3,
            //         ),
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }
}

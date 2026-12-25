import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:travel_project/features/moment/models/custom_album_model.dart';
import 'package:travel_project/features/moment/view_models/manage_moment/post_moment_controller.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

mixin AlbumBottomSheet {
  static void show(List<CustomAlbumModel> albums) {
    final postMomentController = Get.find<PostMomentController>();
    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: bottomSheetRadius),
      SafeArea(
        bottom: false,
        child: DraggableScrollableSheet(
          expand: false,
          snap: true,
          initialChildSize: 0.6,
          minChildSize: 0.25,
          maxChildSize: 0.9,
          snapSizes: const [0.5, 0.9],
          builder: (context, scrollController) {
            return Column(
              children: [
                const Padding(
                  padding: .symmetric(horizontal: 10, vertical: 2),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      SizedBox(width: 40),
                      AppText(
                        text: 'Choose Albums',
                        fontWeight: .w600,
                        fontSize: 16,
                      ),
                      IconButton(
                        onPressed: routeBack,
                        icon: SvgWidget(
                          svg: AssetSVG.cancel,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: albums.length,
                    itemBuilder: (c, i) {
                      return _buildAlbumItem(
                        album: albums[i],
                        onTap: () {
                          postMomentController.changeAlbum(albums[i]);
                          routeBack();
                          Future.delayed(const Duration(milliseconds: 500), () {
                            postMomentController.refreshMedia(
                              clearSelection: false,
                            );
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static Widget _buildAlbumItem({
    required CustomAlbumModel album,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const .only(left: 10, right: 10, bottom: 10),
        color: AppColors.white,
        child: IntrinsicHeight(
          child: Row(
            children: [
              SizedBox(
                width: 75,
                height: 75,
                child: album.thumbnail != null
                    ? ClipRRect(
                        borderRadius: .circular(7),
                        child: AssetEntityImage(
                          album.thumbnail!,
                          fit: BoxFit.cover,
                          isOriginal: false,
                          thumbnailSize: const ThumbnailSize(200, 200),
                        ),
                      )
                    : const Icon(Icons.photo_library),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .center,
                  children: [
                    AppText(text: album.title, fontSize: 16),
                    const SizedBox(height: 5),
                    AppText(
                      text: '${album.count}',
                      color: AppColors.whiteDarker,
                      fontSize: 12,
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

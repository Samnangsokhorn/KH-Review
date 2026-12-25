import 'package:flutter/material.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/core/routes/route.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';

class ReviewPhotoGridWidget extends StatelessWidget {
  const ReviewPhotoGridWidget({
    super.key,
    required this.listMedia,
    this.margin,
  });

  final List<String> listMedia;
  final EdgeInsets? margin;

  List<MediaPreviewModel> get listMediaPreview =>
      listMedia.map((e) => MediaPreviewModel(url: e)).toList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? const .all(10.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Wrap(
            spacing: 3,
            runSpacing: 3,
            alignment: .start,
            children: List.generate(listMedia.length, (index) {
              return GestureDetector(
                onTap: () {
                  goToMediaViewer(
                    context,
                    listMedia: listMediaPreview,
                    currentIndex: index,
                  );
                },
                child: CustomCachedImage(
                  radius: 5,
                  image: listMedia[index],
                  width: (constraints.maxWidth / 3) - 3,
                  height: (constraints.maxWidth / 3) - 3,
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

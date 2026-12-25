// import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class CustomCachedImage extends StatelessWidget {
  const CustomCachedImage({
    super.key,
    required this.image,
    this.radius = 0,
    this.height,
    this.width,
    this.fit,
    this.memCacheWidth,
    this.memCacheHeight,
    this.animatePlaceholder = true,
  });

  final String image;
  final double radius;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final bool animatePlaceholder;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: .circular(radius),
      child: CachedNetworkImage(
        placeholder: (_, url) {
          if (!animatePlaceholder) {
            return ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: SizedBox(width: width, height: height),
            );
          }
          return _buildShimmer(context);
        },
        errorBuilder: (context, url, error) {
          return FittedBox(
            child: Padding(
              padding: const .all(8.0),
              child: Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.whiteDarker.withValues(alpha: 0.3),
              ),
            ),
          );
        },
        imageUrl: image,
        fit: fit ?? .cover,
        width: width,
        height: height,

        //
        memCacheWidth: memCacheWidth,
        memCacheHeight: memCacheHeight,
        fadeInDuration: .zero,
        fadeOutDuration: .zero,
        placeholderFadeInDuration: .zero,
        disablePlaceholderOnCacheHit: true,
      ),
    );
  }

  Widget _buildShimmer(BuildContext context) => Shimmer.fromColors(
    baseColor: Theme.brightnessOf(context) == .dark
        ? AppColors.white.withValues(alpha: 0.7)
        : AppColors.whiteDarker.withValues(alpha: 0.6),
    highlightColor: Theme.brightnessOf(context) == .dark
        ? AppColors.white.withValues(alpha: 0.4)
        : AppColors.whiteDarker.withValues(alpha: 0.3),
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.whiteDarker.withValues(alpha: 0.1),
        borderRadius: .circular(radius),
      ),
    ),
  );
}

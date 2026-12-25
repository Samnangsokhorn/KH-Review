import 'package:travel_project/features/app/chat/models/temp/message_link_preview.dart';
import 'package:travel_project/features/auth/auth.dart';
import 'package:travel_project/core/utils/url_util.dart';

class MessageLinkPreviewCard extends StatelessWidget {
  const MessageLinkPreviewCard({
    super.key,
    required this.preview,
    required this.isMine,
  });

  final MessageLinkPreview preview;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final foreground = isMine ? AppColors.whiteF2 : AppColors.black;
    final secondary = foreground.withValues(alpha: 0.72);
    final imageUrl = preview.imageUrl?.trim();

    return Semantics(
      button: true,
      link: true,
      label: '${preview.title}, ${preview.url}',
      child: InkWell(
        onTap: () => UrlUtil.launch(preview.url),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: isMine
                ? AppColors.black.withValues(alpha: 0.12)
                : AppColors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(10),
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3,
                  color: isMine ? AppColors.whiteF2 : AppColors.primary,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (preview.siteName?.trim().isNotEmpty ?? false)
                          Text(
                            preview.siteName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isMine
                                  ? AppColors.whiteF2
                                  : AppColors.primary,
                              fontSize: getResponsive(11),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Text(
                          preview.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: foreground,
                            fontSize: getResponsive(13),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (preview.description?.trim().isNotEmpty ??
                            false) ...[
                          const SizedBox(height: 2),
                          Text(
                            preview.description!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: secondary,
                              fontSize: getResponsive(11),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (imageUrl != null && imageUrl.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CustomCachedImage(
                      image: imageUrl,
                      animatePlaceholder: false,
                      height: 64,
                      fit: BoxFit.cover,
                      memCacheWidth: 144,
                      memCacheHeight: 144,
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

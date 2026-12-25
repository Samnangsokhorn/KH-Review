import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/chat.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';

class ChatConversationTile extends StatelessWidget {
  const ChatConversationTile({
    super.key,
    required this.thread,
    required this.isRead,
    required this.onTap,
  });

  final ChatThread thread;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(
      context,
    ).textTheme.displayMedium?.color?.withValues(alpha: 0.58);
    final unreadCount = isRead ? 0 : thread.unreadCount;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              _BusinessAvatar(thread: thread),
              const Gap(14),
              Expanded(
                child: Column(
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .start,
                  children: [
                    AppText(
                      text: thread.name,
                      fontSize: 11,
                      fontWeight: .w500,
                      maxLine: 1,
                    ),
                    const Gap(8),
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            text: thread.message,
                            color: secondary,
                            fontSize: 15,
                            maxLine: 1,
                            enableResponsive: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(8),
              Column(
                mainAxisAlignment: .spaceBetween,
                crossAxisAlignment: .end,
                children: [
                  AppText(text: thread.time, color: secondary, fontSize: 11),

                  const Gap(16),

                  if (unreadCount > 0)
                    Container(
                      width: 23,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: .circular(999),
                      ),
                      child: AppText(
                        text: '$unreadCount',
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        enableResponsive: false,
                      ),
                    )
                  else if (thread.isLastMessageMine) ...[
                    _MessageSeenIcon(
                      isSeen: thread.isLastMessageSeen,
                      fallbackColor: secondary,
                    ),
                  ] else
                    const Gap(24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageSeenIcon extends StatelessWidget {
  const _MessageSeenIcon({required this.isSeen, required this.fallbackColor});

  final bool isSeen;
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: isSeen ? 'Seen' : 'Not seen',
      child: Icon(
        isSeen ? Icons.done_all_rounded : Icons.done_rounded,
        size: 17,
        color: isSeen ? Theme.of(context).primaryColor : fallbackColor,
      ),
    );
  }
}

class _BusinessAvatar extends StatelessWidget {
  const _BusinessAvatar({required this.thread});

  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        children: [
          AppSquircleClipper(
            child: CustomCachedImage(
              image: thread.avatarUrl,
              animatePlaceholder: false,
              width: 58,
              height: 58,
              fit: BoxFit.cover,
            ),
          ),
          if (thread.isOnline)
            Positioned(
              right: 0,
              bottom: 1,
              child: Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                  color: const Color(0xFF13C660),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).cardColor,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

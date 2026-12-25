import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/chat.dart';
import 'package:travel_project/shared/widgets/shape/squircle_clipper.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:badges/badges.dart' as badges;
import 'package:travel_project/core/locale/locale_key.dart';

class ChatNotificationTile extends StatelessWidget {
  const ChatNotificationTile({
    super.key,
    required this.onTap,
    required this.notificationUnread,
  });

  final VoidCallback onTap;
  final int notificationUnread;

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(
      context,
    ).textTheme.displayMedium?.color?.withValues(alpha: 0.58);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 90,
          padding: const .symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.07),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.03),
                blurRadius: 9,
                spreadRadius: 2,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: .center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    badges.Badge(
                      showBadge: notificationUnread > 0,
                      badgeAnimation: const badges.BadgeAnimation.fade(
                        toAnimate: false,
                      ),
                      position: badges.BadgePosition.topEnd(top: -10, end: -6),
                      badgeStyle: badges.BadgeStyle(
                        badgeColor: AppColors.red,
                        borderSide: BorderSide(
                          color: Theme.of(context).cardColor,
                          width: 2,
                        ),
                        padding: const EdgeInsets.all(8),
                        elevation: 0,
                      ),
                      badgeContent: AppText(
                        text: notificationUnread.toString(),
                        fontSize: 12,
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      child: AppSquircleClipper(
                        child: Container(
                          width: 60,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                          ),
                          child: Center(
                            child: SvgWidget(
                              svg: AssetSVG.chatNotification,
                              width: 32,
                              height: 32,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Gap(18),
                    Flexible(
                      fit: .loose,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisAlignment: .spaceBetween,
                          crossAxisAlignment: .start,
                          children: [
                            AppText(
                              text: LocaleKeys.notification.tr,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              enableResponsive: false,
                            ),

                            AppText(
                              text:
                                  'ស្វែងយល់ពីគុណភាពថ្មីៗ និងការផ្តល់ជូនពិសេស...',
                              color: secondary,
                              fontSize: 14,
                              maxLine: 1,
                              enableResponsive: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Gap(10),
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 0, right: 4),
                  child: GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.05),
                        border: Border.all(
                          width: 1,
                          color: AppColors.primary.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 12,
                        color: Theme.of(context).textTheme.displayMedium?.color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

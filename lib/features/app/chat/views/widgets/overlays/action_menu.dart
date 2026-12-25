import 'package:gap/gap.dart';
import 'package:travel_project/features/auth/auth.dart';

class ActionMenu extends StatelessWidget {
  const ActionMenu({
    super.key,
    this.onReply,
    this.onEdit,
    this.onCopy,
    this.onSave,
    this.saveTitle,
    this.onForward,
    this.onTogglePin,
    this.onDelete,
    this.onSelect,
    this.isPinned = false,
  });

  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onSave;
  final String? saveTitle;
  final VoidCallback? onForward;
  final VoidCallback? onTogglePin;
  final VoidCallback? onDelete;
  final VoidCallback? onSelect;
  final bool isPinned;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: .circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: .min,
          children: [
            ActionItem(
              title: LocaleKeys.reply,
              onTap: onReply,
              iconAsset: AssetSVG.replyOutline,
            ),

            if (onEdit != null)
              ActionItem(
                title: LocaleKeys.edit,
                onTap: onEdit,
                iconAsset: AssetSVG.chatEdit,
              ),

            if (onCopy != null)
              ActionItem(
                title: LocaleKeys.copy,
                onTap: onCopy,
                iconAsset: AssetSVG.copyOutline,
              ),

            if (onSave != null)
              ActionItem(
                title: saveTitle ?? LocaleKeys.saveFile,
                onTap: onSave,
                iconAsset: AssetSVG.chatDownloadOutline,
              ),

            ActionItem(
              title: LocaleKeys.forward,
              onTap: onForward,
              iconAsset: AssetSVG.chatForwardOutline,
            ),

            if (onTogglePin != null)
              ActionItem(
                title: isPinned ? LocaleKeys.unpin : LocaleKeys.pin,
                onTap: onTogglePin,
                iconAsset: isPinned
                    ? AssetSVG.chatPinFilled
                    : AssetSVG.chatPinOutline,
              ),

            if (onSelect != null)
              ActionItem(
                title: 'Select',
                onTap: onSelect,
                icon: Icons.check_circle_outline,
              ),

            if (onDelete != null)
              ActionItem(
                title: LocaleKeys.delete,
                onTap: onDelete,
                iconAsset: AssetSVG.chatDeleteOutline,
              ),
          ],
        ),
      ),
    );
  }
}

class ActionItem extends StatelessWidget {
  const ActionItem({
    super.key,
    required this.title,
    this.onTap,
    this.iconAsset,
    this.icon,
    this.color,
  }) : assert(iconAsset != null || icon != null);

  final String title;
  final VoidCallback? onTap;
  final String? iconAsset;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreColor = color ?? AppColors.black.withValues(alpha: 0.8);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Container(
        width: 190,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          // mainAxisSize: .min,
          mainAxisAlignment: .start,
          crossAxisAlignment: .center,
          children: [
            // SvgPicture.asset(
            //   iconAsset,
            //   width: 22,
            //   height: 22,
            //   fit: .contain,
            //   colorFilter: color != null
            //       ? ColorFilter.mode(color!, BlendMode.srcIn)
            //       : null,
            // ),
            if (iconAsset != null)
              SvgWidget(
                svg: iconAsset!,
                width: 22,
                height: 22,
                color: foreColor,
              )
            else
              Icon(icon, size: 22, color: foreColor),
            const Gap(14),
            Expanded(
              child: AppText(
                text: title,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: foreColor,
                maxLine: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

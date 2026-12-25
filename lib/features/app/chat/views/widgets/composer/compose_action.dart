import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/home/home.dart';

class ComposeAction extends StatelessWidget {
  const ComposeAction({
    super.key,
    required this.svgPath,
    this.onTap,
    this.offset,
    this.color,
    this.tint,
    this.size,
    this.iconSize = 19,
  });

  final VoidCallback? onTap;
  final String svgPath;
  final Offset? offset;
  final Color? color;
  final Color? tint;
  final double? size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final size = this.size ?? ChatLayout.composerControlSize(context);
    final resolvedIconSize = iconSize * (size / ChatLayout.composerDesignSize);
    final action = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            // color: Colors.black.withValues(alpha: 0.08),
            color:
                Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.08) ??
                Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SizedBox.square(
        dimension: size,
        child: ChatBlurryBackground(
          borderRadius: BorderRadius.circular(size / 2),
          blurSigma: 10,
          grouped: true,
          tint: tint ?? Theme.of(context).cardColor.withValues(alpha: 0.7),
          reduceOnLowEndDevices: true,
          reducedTint:
              tint ?? Theme.of(context).cardColor.withValues(alpha: 0.82),
          padding: const EdgeInsets.all(6),
          child: Center(
            child: Transform.translate(
              offset: offset ?? const Offset(-1, 1),
              child: SvgWidget(
                svg: svgPath,
                width: resolvedIconSize,
                height: resolvedIconSize,
                color:
                    color ?? Theme.of(context).textTheme.displayMedium?.color,
              ),
            ),
          ),
        ),
      ),
    );

    if (onTap == null) return action;

    return GestureDetector(onTap: onTap, child: action);
  }
}

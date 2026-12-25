import 'package:gap/gap.dart';
import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/core/asset/asset_svg.dart';

class RowLocationWidget extends StatelessWidget {
  const RowLocationWidget({
    super.key,
    required this.locationText,
    this.iconColor,
    this.textColor,
    this.enableResponsive = false,
    this.fontSize = 14,
    this.maxLines = 1,
  });

  final Color? iconColor;
  final Color? textColor;
  final String locationText;
  final bool enableResponsive;
  final double fontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .start,
      mainAxisSize: .min,
      crossAxisAlignment: .center,
      children: [
        SvgWidget(
          svg: AssetSVG.location1,
          width: enableResponsive ? getResponsive(14) : 15.5,
          height: enableResponsive ? getResponsive(14) : 15.5,
          color:
              iconColor ??
              Theme.of(
                context,
              ).textTheme.displayMedium?.color?.withValues(alpha: 0.45),
        ),
        const Gap(4),
        Flexible(
          child: Padding(
            padding: const .only(bottom: 2),
            child: AppText(
              text: locationText,
              fontSize: fontSize,
              fontWeight: .w400,
              color:
                  textColor ??
                  Theme.of(
                    context,
                  ).textTheme.displayMedium?.color?.withValues(alpha: 0.45),
              enableResponsive: enableResponsive,
              maxLine: maxLines,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/features/place/models/place_status_model.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/app_translation_controller.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';

enum PlaceStatus { open, close, closingSoon, open24x7 }

class RowOpenCloseTime extends StatelessWidget {
  const RowOpenCloseTime({
    super.key,
    this.placeStatusModel,
    this.prefixIconBuilder,
    this.iconSize = 13,
    this.fontSize = 13,
    this.enableResponsive = false,
  });

  final PlaceStatusModel? placeStatusModel;
  final Widget? Function(Color color)? prefixIconBuilder;
  final double? iconSize;
  final double? fontSize;
  final bool enableResponsive;

  bool get isOpen =>
      checkNull(placeStatusModel?.status).toUpperCase() == 'OPEN';

  bool get isClosed =>
      checkNull(placeStatusModel?.status).toUpperCase() == 'CLOSED';

  bool get isClosingSoon =>
      checkNull(placeStatusModel?.status).toUpperCase() == 'CLOSING_SOON';

  bool get is24x7 =>
      checkNull(placeStatusModel?.status).toUpperCase() == 'OPEN_24_7';

  Color get color {
    if (isOpen || is24x7) return HexColor.fromHex('#0CBF6C');
    if (isClosed) return AppColors.red;
    if (isClosingSoon) return HexColor.fromHex('#FAA023');
    return AppColors.transparent;
  }

  PlaceStatus get currentStatus {
    if (isOpen) return .open;
    if (isClosed) return .close;
    if (isClosingSoon) return .closingSoon;
    if (is24x7) return .open24x7;
    return .open;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        prefixIconBuilder?.call(color) ??
            SvgWidget(
              svg: AssetSVG.clock,
              color: color,
              width: iconSize,
              height: iconSize,
            ),
        const Gap(4),
        AppText(
          text: AppTranslationController.find.isENG
              ? checkNull(placeStatusModel?.labelEn)
              : checkNull(placeStatusModel?.labelKh),
          fontSize: fontSize,
          color: color,
          enableResponsive: enableResponsive,
          fontWeight: .w500,
        ),
        Container(
          width: 3,
          height: 3,
          margin: const .symmetric(horizontal: 5),
          decoration: BoxDecoration(
            shape: .circle,
            color: Theme.of(
              context,
            ).textTheme.displayMedium?.color?.withValues(alpha: 0.3),
          ),
        ),
        if (!is24x7)
          AppText(
            text: AppTranslationController.find.isENG
                ? checkNull(placeStatusModel?.timeTextEn)
                : checkNull(placeStatusModel?.timeTextKh),
            fontSize: fontSize,
            enableResponsive: enableResponsive,
            color: Theme.of(
              context,
            ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
            fontWeight: .w500,
          ),
        if (is24x7)
          Container(
            padding: const .symmetric(horizontal: 3, vertical: 2),
            decoration: BoxDecoration(
              color: HexColor.fromHex('#0070FF'),
              borderRadius: .circular(4),
            ),
            child: AppText(
              text: '24/7',
              color: AppColors.white,
              fontWeight: .w600,
              fontSize: (fontSize ?? 3) - 3,
              enableResponsive: enableResponsive,
            ),
          ),
      ],
    );
  }
}

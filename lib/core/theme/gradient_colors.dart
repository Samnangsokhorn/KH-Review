import 'package:flutter/material.dart';
import 'package:travel_project/core/utils/enum/enum_gradient_direction.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class GradientColors {
  const GradientColors._();

  static LinearGradient blue({EnumGradientDir? direction}) {
    return _generateGradient(direction ?? .ltr, [
      AppColors.blueDarker,
      AppColors.blueDarker,
      HexColor.fromHex('#66A9FF'),
    ]);
  }

  static LinearGradient redL2({EnumGradientDir? direction}) =>
      _generateGradient(direction ?? .ltr, [
        HexColor.fromHex('#FB3100'),
        HexColor.fromHex('#FE613C'),
      ]);

  static LinearGradient orangeLL22({EnumGradientDir? direction}) =>
      _generateGradient(direction ?? .ltr, [
        HexColor.fromHex('#FFFFFF'),
        HexColor.fromHex('#FFF4F1'),
      ]);

  static LinearGradient islandCardColor({EnumGradientDir? direction}) =>
      _generateGradient(direction ?? .ltr, [
        HexColor.fromHex('#EFF6FF'),
        HexColor.fromHex('#FFFFFF'),
      ]);

  static LinearGradient whiteBGLBusinessPFColor() => LinearGradient(
    begin: .topCenter,
    end: .bottomCenter,
    stops: const [0.02, 0.1],
    colors: [HexColor.fromHex('#F6F2FF'), HexColor.fromHex('#FFFFFF')],
  );

  static LinearGradient categoryBG({EnumGradientDir? direction}) =>
      _generateGradient(direction ?? .ltr, [
        HexColor.fromHex('#F3F6FF'),
        AppColors.white,
      ]);

  static LinearGradient authBg({EnumGradientDir? direction}) =>
      _generateGradient(
        direction ?? .ttb,
        [
          AppColors.white.withValues(alpha: .20),
          AppColors.white,
          AppColors.white,
        ],
        stops: const [0, 0.0707474, 1],
      );

  static LinearGradient authPanelFade({
    required Color color,
    List<double>? stops,
  }) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      color.withValues(alpha: 0.10),
      color.withValues(alpha: 0.55),
      color.withValues(alpha: 0.80),
      color.withValues(alpha: 0.80),
    ],
    stops: stops ?? const [0.0, 0.08, 0.18, 1.0],
  );
}

LinearGradient _generateGradient(
  EnumGradientDir dir,
  List<Color> colors, {
  List<double>? stops,
}) {
  switch (dir) {
    //  Left to Right
    case .ltr:
      return LinearGradient(
        begin: .centerLeft,
        end: .centerRight,
        colors: colors,
        stops: stops,
      );
    //  Right to Left
    case .rtl:
      return LinearGradient(
        begin: .centerRight,
        end: .centerLeft,
        colors: colors,
        stops: stops,
      );
    // Top To Bottom
    case .ttb:
      return LinearGradient(
        begin: .topCenter,
        end: .bottomCenter,
        colors: colors,
        stops: stops,
      );
    //  Bottom To Top
    case .btt:
      return LinearGradient(
        begin: .bottomCenter,
        end: .topCenter,
        colors: colors,
        stops: stops,
      );

    //  Top Left to Bottom Right
    case .tlbr:
      return LinearGradient(
        begin: .topLeft,
        end: .bottomRight,
        colors: colors,
        stops: stops,
      );
    //  Top Right to Bottom Left
    case .trbl:
      return LinearGradient(
        begin: .topRight,
        end: .bottomLeft,
        colors: colors,
        stops: stops,
      );
    //  Bottom Left to Top Right
    case .bltr:
      return LinearGradient(
        begin: .bottomLeft,
        end: .topRight,
        colors: colors,
        stops: stops,
      );
    //  Bottom Right to Top Left
    case .brtl:
      return LinearGradient(
        begin: .bottomRight,
        end: .topLeft,
        colors: colors,
        stops: stops,
      );
  }
}

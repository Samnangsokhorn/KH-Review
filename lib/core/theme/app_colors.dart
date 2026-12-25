import 'package:flutter/material.dart';

abstract final class AppColors {
  const AppColors._();
  // Light mode
  static const Color primary = Color(0xFF0070FF);
  static const Color primaryLight = Color(0xFF0070FF);
  static const Color primaryDark = Color(0xFF0C0C27);
  static const Color red = Color(0xFFFB3100);
  static const Color redBright = Color(0xFFFF3F3F);
  static const Color redDarker = Color(0xFF971D00);
  static const Color lightBlue = Color(0xFFEFF7FF);
  static const Color blue = Color(0xFF4379F2);
  static const Color blueDarker = Color(0xFF0070FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color whiteDarker = Color(0xFF595959);
  static const Color whiteF1 = Color(0xFFF1F1F1);
  static const Color whiteF2 = Color(0xFFF2F2F2);
  static const Color whiteF8 = Color(0xFFF8F8F8);
  static const Color yellow = Color(0xFFFAB02F);
  static const Color lightYellow = Color(0xFFFFCC59);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF8CA0B7);
  static const Color transparent = Color(0x00000000);
  static const Color borderColor = Color(0xFFEBEBEB);
  static const Color green = Color(0xFF15BC1A);
}

class HexColor {
  static Color fromHex(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return AppColors.white;
    }
  }
}

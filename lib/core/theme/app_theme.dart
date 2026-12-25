import 'package:flutter/material.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get theme => ThemeData(
    useMaterial3: false,
    brightness: .light,
    primaryColor: AppColors.primary,
    primaryColorLight: AppColors.primary,
    primaryColorDark: AppColors.primaryDark,
    appBarTheme: _appBarTheme.copyWith(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.black,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.white,
    ),
    bottomSheetTheme: _bottomSheetTheme,
    cardColor: AppColors.white,
    cardTheme: _cardTheme.copyWith(
      shadowColor: HexColor.fromHex('#D1DAE4').withValues(alpha: 0.60),
    ),
    dialogTheme: _dialogTheme,
    elevatedButtonTheme: _elevatedButtonThemeData,
    inputDecorationTheme: _inputDecorationTheme,
    outlinedButtonTheme: _outlinedButtonThemeData,
    scaffoldBackgroundColor: AppColors.white,
    tabBarTheme: _tabBarTheme,
    textTheme: LightAppTextTheme(),
    iconTheme: IconThemeData(color: AppColors.black),
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: false,
    brightness: .dark,
    primaryColor: AppColors.primary,
    primaryColorLight: AppColors.primary,
    primaryColorDark: AppColors.primaryDark,
    appBarTheme: _appBarTheme.copyWith(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: AppColors.white,
    ),
    bottomSheetTheme: _bottomSheetTheme.copyWith(
      backgroundColor: AppColors.primaryDark,
      modalBarrierColor: AppColors.white.withValues(alpha: 0.08),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.primaryDark,
    ),
    tabBarTheme: _tabBarTheme,
    cardColor: AppColors.primaryDark,
    cardTheme: _cardTheme.copyWith(color: AppColors.primaryDark),
    dialogTheme: _dialogTheme.copyWith(
      backgroundColor: AppColors.primaryDark,
      barrierColor: AppColors.black.withValues(alpha: 0.5),
    ),
    elevatedButtonTheme: _elevatedButtonThemeData,
    inputDecorationTheme: _inputDecorationTheme.copyWith(
      fillColor: HexColor.fromHex('#0070FF').withValues(alpha: 0.16),
    ),
    outlinedButtonTheme: _outlinedButtonThemeData,
    scaffoldBackgroundColor: AppColors.primaryDark,
    textTheme: DarkAppTextTheme(),
    iconTheme: IconThemeData(color: AppColors.white),
  );

  static final _appBarTheme = AppBarTheme(
    titleSpacing: 0,
    centerTitle: true,
    backgroundColor: AppColors.white,
    titleTextStyle: AppTextStyle(
      color: AppColors.black,
      fontSize: getResponsive(18),
      fontWeight: .w700,
    ),
  );

  static final _buttonStyle = ButtonStyle(
    elevation: .all(0),
    foregroundColor: WidgetStatePropertyAll(AppColors.black),
    fixedSize: const WidgetStatePropertyAll(Size(double.infinity, 48)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: .circular(defaultRadius),
        side: .none,
      ),
    ),
  );

  static final _bottomSheetTheme = BottomSheetThemeData(
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(borderRadius: bottomSheetRadius),
  );

  static final _cardTheme = CardThemeData(
    color: AppColors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    shadowColor: HexColor.fromHex('#0070FF').withValues(alpha: 0.15),
  );

  static DialogThemeData get _dialogTheme => DialogThemeData(
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(borderRadius: .circular(12)),
  );

  static final _elevatedButtonThemeData = ElevatedButtonThemeData(
    style: _buttonStyle.copyWith(
      foregroundColor: WidgetStatePropertyAll(AppColors.white),
      backgroundColor: WidgetStatePropertyAll(AppColors.transparent),
    ),
  );

  static final _inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: HexColor.fromHex('#F7FBFF'),
    contentPadding: const .symmetric(horizontal: 15),
    hintStyle: AppTextStyle(),
    labelStyle: AppTextStyle(),
    errorStyle: AppTextStyle(color: AppColors.red, fontSize: 12),
    floatingLabelStyle: AppTextStyle(color: AppColors.blueDarker),
    focusColor: AppColors.blueDarker,
    outlineBorder: BorderSide(width: 1, color: AppColors.blue),
    border: OutlineInputBorder(
      borderRadius: .circular(defaultRadius),
      borderSide: BorderSide(
        width: 1,
        color: AppColors.blue.withValues(alpha: 0.3),
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: .circular(defaultRadius),
      borderSide: BorderSide(width: 1, color: AppColors.red),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: .circular(defaultRadius),
      borderSide: BorderSide(width: 1, color: AppColors.blueDarker),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: .circular(defaultRadius),
      borderSide: BorderSide(
        width: 1,
        color: AppColors.blue.withValues(alpha: 0.3),
      ),
    ),
  );

  static final _outlinedButtonThemeData = OutlinedButtonThemeData(
    style: _buttonStyle.copyWith(
      foregroundColor: WidgetStatePropertyAll(AppColors.black),
    ),
  );

  static final _tabBarTheme = TabBarThemeData(
    dividerHeight: 0,
    indicatorSize: TabBarIndicatorSize.tab,
    labelPadding: .only(top: 2),
    unselectedLabelStyle: AppTextStyle(
      fontSize: getResponsive(10),
      fontWeight: .bold,
      color: AppColors.blueDarker,
    ),
    labelStyle: AppTextStyle(
      fontSize: getResponsive(10),
      fontWeight: .bold,
      color: AppColors.blueDarker,
    ),
    indicator: BoxDecoration(
      border: Border(bottom: BorderSide(width: 3, color: AppColors.blueDarker)),
    ),
    indicatorColor: AppColors.blueDarker,
    overlayColor: WidgetStatePropertyAll(AppColors.transparent),
    textScaler: .noScaling,
  );
}

class AppTextTheme extends TextTheme {
  AppTextTheme({required Color color})
    : super(
        displayLarge: AppTextStyle(
          color: color,
          fontSize: 57,
          height: 64 / 57,
          fontWeight: .w400,
          letterSpacing: -0.25,
        ),
        displayMedium: AppTextStyle(
          color: color,
          fontSize: 45,
          height: 52 / 45,
          fontWeight: .w400,
          letterSpacing: 0,
        ),
        displaySmall: AppTextStyle(
          color: color,
          fontSize: 36,
          height: 44 / 36,
          fontWeight: .w400,
          letterSpacing: 0,
        ),
        headlineLarge: AppTextStyle(
          color: color,
          fontSize: 32,
          height: 40 / 32,
          fontWeight: .w400,
          letterSpacing: 0,
        ),
        headlineMedium: AppTextStyle(
          color: color,
          fontSize: 28,
          height: 36 / 28,
          fontWeight: .w400,
          letterSpacing: 0,
        ),
        headlineSmall: AppTextStyle(
          color: color,
          fontSize: 24,
          height: 32 / 24,
          fontWeight: .w400,
          letterSpacing: 0,
        ),
        titleLarge: AppTextStyle(
          color: color,
          fontSize: 22,
          height: 28 / 22,
          fontWeight: .w500,
          letterSpacing: 0,
        ),
        titleMedium: AppTextStyle(
          color: color,
          fontSize: 16,
          height: 24 / 16,
          fontWeight: .w500,
          letterSpacing: 0.15,
        ),
        titleSmall: AppTextStyle(
          color: color,
          fontSize: 14,
          height: 20 / 14,
          fontWeight: .w500,
          letterSpacing: 0.1,
        ),
        bodyLarge: AppTextStyle(
          color: color,
          fontSize: 16,
          height: 24 / 16,
          fontWeight: .w400,
          letterSpacing: 0.5,
        ),
        bodyMedium: AppTextStyle(
          color: color,
          fontSize: 14,
          height: 20 / 14,
          fontWeight: .w400,
          letterSpacing: 0.25,
        ),
        bodySmall: AppTextStyle(
          color: color,
          fontSize: 12,
          height: 16 / 12,
          fontWeight: .w400,
          letterSpacing: 0.4,
        ),
        labelLarge: AppTextStyle(
          color: color,
          fontSize: 14,
          height: 20 / 14,
          fontWeight: .w500,
          letterSpacing: 0.1,
        ),
        labelMedium: AppTextStyle(
          color: color,
          fontSize: 12,
          height: 16 / 12,
          fontWeight: .w500,
          letterSpacing: 0.5,
        ),
        labelSmall: AppTextStyle(
          color: color,
          fontSize: 11,
          height: 16 / 11,
          fontWeight: .w500,
          letterSpacing: 0.5,
        ),
      );
}

class DarkAppTextTheme extends AppTextTheme {
  DarkAppTextTheme() : super(color: AppColors.white);
}

class LightAppTextTheme extends AppTextTheme {
  LightAppTextTheme() : super(color: AppColors.black);
}

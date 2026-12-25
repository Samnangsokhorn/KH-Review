import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/locale/languages/locale_en.dart';
import 'package:travel_project/core/locale/languages/locale_kh.dart';

class AppTranslation extends Translations {
  static const localeENG = Locale('en', 'US');
  static const localeKH = Locale('km', 'KH');

  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': LocaleEN.keyValue,
    'km_KH': LocaleKH.keyValue,
  };
}

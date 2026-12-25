import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/locale/app_translation.dart';

enum Language { kh, english }

class AppTranslationController extends GetxController {
  static AppTranslationController get find =>
      Get.find<AppTranslationController>();

  Rx<Language> language = Language.kh.obs;

  bool get isKH => language.value == .kh;

  bool get isENG => language.value == .english;

  late Locale locale;

  @override
  void onInit() {
    changeLanguage(language.value);
    super.onInit();
  }

  void changeLanguage(Language language) {
    this.language(language);
    switch (language) {
      case .kh:
        locale = AppTranslation.localeKH;
        break;
      case .english:
        locale = AppTranslation.localeENG;
        break;
    }

    Get.updateLocale(locale);
  }

  String getLanguageCode() => locale.languageCode;
}

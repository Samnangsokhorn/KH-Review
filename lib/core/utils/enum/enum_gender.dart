import 'package:get/get.dart';
import 'package:travel_project/core/locale/locale_key.dart';

enum EnumGender { male, female, preferNoToSay }

extension EnumGenderExtension on EnumGender {
  bool get isMale => this == .male;

  bool get isFemale => this == .female;

  bool get isPreferNoToSay => this == .preferNoToSay;

  String get label {
    switch (this) {
      case .male:
        return LocaleKeys.male.tr;
      case .female:
        return LocaleKeys.female.tr;
      case .preferNoToSay:
        return LocaleKeys.preferNotToSay.tr;
    }
  }

  String get value {
    switch (this) {
      case .male:
        return 'Male';
      case .female:
        return 'Female';
      case .preferNoToSay:
        return 'Prefer not to say';
    }
  }
}

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/utils/enum/enum_place_category.dart';
import 'package:travel_project/core/constant/app_size.dart';

String checkNull(String? text) {
  if (text == null || text == '') return '';
  return text;
}

String convertIntToString(int? number) {
  if (number == null) return '';
  return number.toString();
}

double convertStringToDouble(String? text) {
  if (text == null || text == '') return 0;
  return double.parse(text);
}

String stringAsFixed(double? value, {int? digit}) {
  if (value == null) return '';
  String str = value.toStringAsFixed(digit ?? 3);
  str = str.replaceFirst(RegExp(r'(\.0*|(?<=\.\d{0,2})0*)$'), '');
  return str;
}

void dismissKeyboard() {
  if (FocusManager.instance.primaryFocus?.hasFocus ?? false) {
    FocusManager.instance.primaryFocus?.unfocus();
  }
}

// 720px is a medium screen height
//  ----- Screen height >= 900 : IPhone X -> IPhone 15 Pro Max, Tablet, IPad...
//  ----- Screen height < 900 : IPhone 8 Plus -> Lower series, or Some Android Mobile Phone...
double getResponsive(double size) => (size / 720) * AppSize.appHeight;

bool isValidUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

bool isImageUrl(String url) {
  final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
  const extensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
  return extensions.any(path.endsWith);
}

bool isVideoUrl(String url) {
  final videoExtensions = [
    '.mp4',
    '.mov',
    '.avi',
    '.mkv',
    '.webm',
    '.flv',
    '.wmv',
    '.m4v',
    '.3gp',
  ];

  final lowercaseUrl = url.toLowerCase();
  return videoExtensions.any((ext) => lowercaseUrl.contains(ext));
}

bool isOfficeFile(String url) {
  const officeExtensions = [
    '.doc',
    '.docx',
    '.docm',
    '.xls',
    '.xlsx',
    '.xlsm',
    '.xlsb',
    '.ppt',
    '.pptx',
    '.pptm',
    '.accdb',
    '.mdb',
    '.pub',
    '.one',
    '.vsd',
    '.vsdx',
    '.mpp',
    '.msg',
    '.pdf',
  ];

  final lowercaseUrl = url.toLowerCase();
  return officeExtensions.any((ext) => lowercaseUrl.contains(ext));
}

String formatPhoneNumber(String? phone) {
  if (phone == null || phone.trim().isEmpty) return '';

  final cleaned = phone.trim().replaceAll(RegExp(r'\s+'), '');

  if (cleaned.startsWith('+855')) {
    return cleaned.replaceFirst('+855', '855');
  }

  if (cleaned.startsWith('855')) {
    return cleaned;
  }

  if (cleaned.startsWith('0')) {
    return '855${cleaned.substring(1)}';
  }

  return '855$cleaned';
}

LatLng? splitLatLong({String? input}) {
  if (input == null) return null;
  String lat = input.split(',').first;
  String long = input.split(',').last;
  return LatLng(convertStringToDouble(lat), convertStringToDouble(long));
}

String getMarkerIconByPlaceCategory(EnumPlaceCategory placeCategory) {
  switch (placeCategory) {
    case .accommodation:
      return AssetImages.accommodationPin;
    case .attraction:
      return AssetImages.attractionPin;
    case .coffeeBakery:
      return AssetImages.coffeeBakeryPin;
    case .eatery:
      return AssetImages.eateryPin;
    case .eatRelax:
      return AssetImages.eatRelaxPin;
    case .mall:
      return AssetImages.mallPin;
    case .rental:
      return AssetImages.rentalPin;
  }
}

String appendString({required List<String> list, String separator = ' | '}) {
  if (list.isNotEmpty) {
    List<String> tempList = [];
    for (var str in list) {
      tempList.add(str);
    }
    if (tempList.isEmpty) return '';
    return tempList.join(separator);
  }
  return '';
}

String maskPhoneNumber(String phone) {
  // Remove spaces, dashes, and other non-number characters except "+"
  String cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');

  // Convert +855 format to local 0 format
  if (cleaned.startsWith('0')) {
    cleaned = '855${cleaned.substring(2)}';
  }
  // Example: 010922833
  if (cleaned.length < 6) {
    return phone;
  }

  final prefix = cleaned.substring(0, 5);
  final lastTwoDigits = cleaned.substring(cleaned.length - 2);

  return '$prefix ** ** $lastTwoDigits';
}

String maskEmail(String email) {
  final atIndex = email.lastIndexOf('@');

  final username = email.substring(0, atIndex);

  final domain = email.substring(atIndex + 1);

  if (username.length <= 5) {
    return email;
  }

  if (username.length == 1) {
    return '***@$domain';
  }

  final firstTwoCharacters = username.substring(0, 3);

  final lastCharacter = username.substring(username.length - 2);

  return '$firstTwoCharacters***$lastCharacter@$domain';
}

enum EnumInputType { username, email, phone }

EnumInputType determineInputType(String input) {
  final value = input.trim();

  if (value.contains('@')) {
    return .email;
  } else if (RegExp(r'^\+?[\d\s().-]+$').hasMatch(value)) {
    return .phone;
  } else {
    return .username;
  }
}

String getInputValueByType(String value) {
  final type = determineInputType(value);

  switch (type) {
    case .phone:
      return formatPhoneNumber(value);
    case .email:
      return value.toLowerCase();
    case .username:
      return value.toLowerCase();
  }
}

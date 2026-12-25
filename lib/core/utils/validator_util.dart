import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';

class ValidatorUtil {
  static String? phoneUsernameAndEmail(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) {
      return LocaleKeys.pleaseEnterYourPhoneUsernameOrEmail.tr;
    }

    var type = determineInputType(value);

    switch (type) {
      case .email:
        return email(value);
      case .phone:
        return phone(value);
      case .username:
        return username(value);
    }
  }

  static String? email(String? v) {
    final email = v?.trim().toLowerCase() ?? '';

    if (email.isEmpty) {
      return LocaleKeys.pleaseEnterEmail.tr;
    }

    if (email.length > 254) {
      return 'Email is too long';
    }

    final emailRegex = RegExp(
      r"^[a-z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-z0-9-]+(?:\.[a-z0-9-]+)+$",
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Enter a valid email address';
    }

    if (email.contains('..')) {
      return 'Email cannot contain consecutive periods';
    }

    final parts = email.split('@');
    if (parts.length != 2) {
      return 'Enter a valid email address';
    }

    final localPart = parts[0];
    final domain = parts[1];

    if (localPart.startsWith('.') || localPart.endsWith('.')) {
      return 'Email cannot start or end with a period';
    }

    if (domain.startsWith('-') || domain.endsWith('-')) {
      return 'Email domain is invalid';
    }

    return null;
  }

  static String? phone(String? v) {
    final phone = formatPhoneNumber(v?.trim() ?? '');

    if (phone.isEmpty) {
      return LocaleKeys.pleaseEnterPhoneNumber.tr;
    }

    final phoneRegex = RegExp(r'^(?:(?:\+?855|0)[1-9]\d{7,8})$');

    if (!phoneRegex.hasMatch(phone)) {
      return 'The provided phone number is invalid.';
    }

    return null;
  }

  static String? username(String? v) {
    final username = v ?? '';

    if (username.trim().isEmpty) {
      return LocaleKeys.pleaseEnterUsername.tr;
    }

    if (username.length < 3) {
      return 'Username must be at least 3 characters long';
    }

    if (username.length > 30) {
      return 'Username must be 30 characters or fewer';
    }

    if (RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(username)) {
      return 'Username cannot be an email address';
    }

    if (!RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(username)) {
      return 'Use only English letters, numbers, periods, and underscores';
    }

    if (RegExp(r'\s').hasMatch(username)) {
      return 'Username cannot contain spaces';
    }

    if (RegExp(r'^[0-9]+$').hasMatch(username)) {
      return 'Username cannot contain only numbers';
    }

    if (RegExp(r'[._]{3,}').hasMatch(username)) {
      return 'Username cannot have 3 or more dots or underscores in a row';
    }

    if (!RegExp(r'[a-z]').hasMatch(username)) {
      return 'Username must include at least one letter';
    }

    return null;
  }

  static String? password(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty || value.length < 6) {
      return LocaleKeys.pleaseEnterPasswordAtLeast6Chars.tr;
    }
    return null;
  }

  static String? otp(
    String? v, {
    bool toManyAttempts = false,
    bool wrongVerify = false,
    bool otpExpired = false,
  }) {
    if (wrongVerify) {
      return LocaleKeys.wrongVerifyingOTP.tr;
    } else if (toManyAttempts) {
      return LocaleKeys.otpReachedLimitAttempts.tr;
    } else if (otpExpired) {
      return 'OTP បានផុតសុពលភាព សូមស្នើម្ដងទៀត';
    }
    return null;
  }

  static String? dateOfBirth(String? v) {
    if (v == null || v.isEmpty || v.trim().isEmpty) {
      return LocaleKeys.pleaseChooseDOB.tr;
    }
    return null;
  }

  static String? gender(String? v) {
    if (v == null || v.isEmpty || v.trim().isEmpty) {
      return LocaleKeys.pleaseChooseGender.tr;
    }
    return null;
  }

  static String? comfirmPassword({
    String? v,
    required TextEditingController passwordController,
    required TextEditingController cPasswordController,
  }) {
    if (v == null || v.isEmpty || v.trim().isEmpty) {
      return LocaleKeys.pleaseEnterConfirmPassword.tr;
    } else if (v.length < 6 || v.trim().isEmpty) {
      return LocaleKeys.pleaseEnterPasswordAtLeast6Chars.tr;
    } else if (passwordController.text != cPasswordController.text) {
      return LocaleKeys.yourPasswordIsNotMatch.tr;
    }
    return null;
  }
}

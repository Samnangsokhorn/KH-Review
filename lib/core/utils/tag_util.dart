import 'package:flutter/material.dart';
import 'package:get/get.dart';

mixin TagUtil {
  static String create(String id) => '[#$id]';

  static String generate() => UniqueKey().toString();

  static String get() => Get.arguments != null
      ? Get.arguments['tag'] ?? '[#default]'
      : '[#default]';
}

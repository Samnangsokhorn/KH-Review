import 'dart:async';
import 'package:flutter/services.dart';

class VibrateUtil {
  static void active() {
    try {
      unawaited(HapticFeedback.lightImpact());
    } catch (_) {}
  }
}

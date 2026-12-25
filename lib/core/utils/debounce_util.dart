import 'dart:async';
import 'package:flutter/material.dart';

class DebounceUtil {
  VoidCallback? onActive;
  TextEditingController controller;
  Duration? duration;

  DebounceUtil({required this.controller, this.onActive, this.duration});

  String? _debounceLastText;
  Timer? _debounceTimer;

  void execute() {
    if (_debounceLastText == controller.value.text) return;
    _debounceLastText = controller.value.text;
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(
      duration ?? Duration(milliseconds: 500),
      () => onActive?.call(),
    );
  }

  void dispose() {
    _debounceTimer?.cancel();
  }
}

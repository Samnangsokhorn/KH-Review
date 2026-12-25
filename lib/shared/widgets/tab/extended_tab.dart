import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExtendedTab extends Tab {
  final String label;
  ExtendedTab({super.key, required this.label}) : super(text: label.tr);
}

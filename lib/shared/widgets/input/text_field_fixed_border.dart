import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/locale/locale_key.dart';

class TextFieldFixedBorder extends StatelessWidget {
  const TextFieldFixedBorder({
    super.key,
    this.hintText,
    this.controller,
    this.onChanged,
  });
  final String? hintText;
  final TextEditingController? controller;
  final void Function(String value)? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: (v) => onChanged?.call(v),
      decoration: InputDecoration(
        hintText: hintText ?? '${LocaleKeys.search.tr}...',
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: .circular(65),
          borderSide: BorderSide(color: AppColors.borderColor, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: .circular(65),
          borderSide: BorderSide(color: AppColors.borderColor, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: .circular(65),
          borderSide: BorderSide(color: AppColors.borderColor, width: 1.0),
        ),
      ),
    );
  }
}

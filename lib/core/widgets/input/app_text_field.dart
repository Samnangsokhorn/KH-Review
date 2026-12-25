import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class AppTextField extends TextFormField {
  AppTextField({
    super.key,
    super.controller,
    super.focusNode,
    super.validator,
    super.inputFormatters,
    super.onChanged,
    super.keyboardType,
    super.textInputAction,
    super.enabled,
    super.autofillHints,
    super.maxLength,
    super.maxLines = 1,
    super.minLines,
    super.obscureText = false,
    this.labelText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.onPrefixIconTap,
    this.onSuffixIconTap,
    this.onTap,
    this.isFilled = true,
    this.readOnly = false,
    this.isRequired = false,
    this.isPrefixIconWithBG = true,
    this.normalLabelColor = AppColors.whiteDarker,
    this.focusedLabelColor = AppColors.blueDarker,
    this.errorLabelColor = AppColors.red,
  }) : super(
         onTap: onTap,
         readOnly: readOnly,
         canRequestFocus: !readOnly,
         obscuringCharacter: '*',
         style: AppTextStyle(
           fontSize: 18,
           color: Get.isDarkMode ? AppColors.white : normalLabelColor,
         ),
         decoration: InputDecoration(
           filled: isFilled,
           contentPadding: const .symmetric(horizontal: 15, vertical: 18),
           label: labelText == null
               ? null
               : Text.rich(
                   TextSpan(
                     text: labelText.tr,
                     children: [
                       if (isRequired)
                         TextSpan(
                           text: ' *',
                           style: TextStyle(
                             color: AppColors.red,
                             fontWeight: FontWeight.w700,
                           ),
                         ),
                     ],
                   ),
                 ),
           labelStyle: AppTextStyle(
             fontWeight: FontWeight.w400,
             fontSize: getResponsive(13),
             color: Get.isDarkMode ? AppColors.white : normalLabelColor,
             overflow: TextOverflow.ellipsis,
           ),
           floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
             final Color color;
             if (states.contains(WidgetState.error)) {
               color = errorLabelColor;
             } else if (states.contains(WidgetState.focused)) {
               color = focusedLabelColor;
             } else {
               color = Get.isDarkMode ? AppColors.white : normalLabelColor;
             }
             return AppTextStyle(
               fontSize: 14,
               fontWeight: FontWeight.w500,
               color: color,
             );
           }),
           prefixIcon: prefixIcon == null
               ? null
               : Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     AnimatedSize(
                       duration: const Duration(milliseconds: 250),
                       alignment: Alignment.centerLeft,
                       curve: Curves.fastOutSlowIn,
                       child: GestureDetector(
                         onTap: onPrefixIconTap,
                         child: isPrefixIconWithBG
                             ? Container(
                                 margin: const .symmetric(horizontal: 8),
                                 padding: const .all(10),
                                 decoration: BoxDecoration(
                                   color: AppColors.white,
                                   shape: BoxShape.circle,
                                 ),
                                 child: prefixIcon,
                               )
                             : Padding(
                                 padding: const .all(10),
                                 child: prefixIcon,
                               ),
                       ),
                     ),
                     Container(
                       width: 1,
                       height: 20,
                       margin: const .only(right: 8),
                       color: AppColors.borderColor,
                     ),
                   ],
                 ),
           suffixIcon: suffixIcon == null
               ? null
               : GestureDetector(
                   onTap: onSuffixIconTap,
                   child: Padding(
                     padding: const EdgeInsets.all(13),
                     child: suffixIcon,
                   ),
                 ),

           helper: helperText == null
               ? null
               : Text(
                   helperText,
                   maxLines: 3,
                   textAlign: TextAlign.start,
                   style: AppTextStyle(
                     fontSize: 14,
                     color: AppColors.whiteDarker,
                   ),
                 ),
         ),
       );

  final bool isFilled;
  final bool readOnly;
  final bool isRequired;
  final bool isPrefixIconWithBG;

  final String? labelText;
  final String? helperText;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final VoidCallback? onTap;
  final VoidCallback? onPrefixIconTap;
  final VoidCallback? onSuffixIconTap;

  final Color normalLabelColor;
  final Color focusedLabelColor;
  final Color errorLabelColor;
}

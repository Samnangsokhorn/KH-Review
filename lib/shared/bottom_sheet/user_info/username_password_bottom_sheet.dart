// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:travel_project/features/auth/views/widgets/username_textfield.dart';
// import 'package:travel_project/shared/widgets/input/custom_text_field.dart';
// import 'package:travel_project/utils/asset/asset_svg.dart';
// import 'package:travel_project/utils/methods/methods.dart';
// import 'package:travel_project/features/app/account/view_models/account_controller.dart';
// import 'package:travel_project/shared/bottom_sheet/app_bottom_sheet/app_bottom_sheet.dart';
// import 'package:travel_project/shared/widgets/button/primary_string_button.dart';
// import 'package:travel_project/utils/methods/validator_util.dart';
// import 'package:travel_project/utils/theme/app_colors.dart';
// import 'package:travel_project/utils/locale/locale_key.dart';
// import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
// import 'package:travel_project/shared/widgets/text/text_widget.dart';

// class UsernamePasswordBottomSheet extends AppBottomSheet {
//   final AccountController controller;
//   UsernamePasswordBottomSheet({required this.controller})
//     : super(
//         child: Flexible(
//           child: Form(
//             key: controller.formKey,
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SizedBox(height: 15),
//                   const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 8),
//                     child: TextWidget(
//                       text:
//                           'សូមបន្ថែមពាក្យសម្ងាត់ \nនិងកែសម្រួលឈ្មោះសម្រាប់ចូលគណនី',
//                       fontSize: 19,
//                       fontWeight: FontWeight.w600,
//                       maxLine: 3,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   UsernameTextField(
//                     controller: controller.usernameSuggestionController,
//                   ),
//                   Obx(
//                     () => Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const SizedBox(height: 10),
//                         CustomTextField(
//                           controller: controller.passwordController,
//                           obscureText: controller.isPassSecured.value,
//                           onSuffixIconTap: () =>
//                               controller.changePassVisibleStatus(),
//                           prefixIcon: const SvgWidget(svg: AssetSVG.lock),
//                           suffixIcon: SvgWidget(
//                             svg: controller.isPassSecured.value
//                                 ? AssetSVG.hide
//                                 : AssetSVG.eye,
//                           ),
//                           validator: ValidatorUtil.password,
//                           labelText: LocaleKeys.password,
//                           isRequired: true,
//                         ),
//                         const SizedBox(height: 10),
//                         CustomTextField(
//                           controller: controller.cPasswordController,
//                           onSuffixIconTap: () =>
//                               controller.changeCPassVisibleStatus(),
//                           obscureText: controller.isCPassSecured.value,
//                           prefixIcon: const SvgWidget(svg: AssetSVG.lock),
//                           suffixIcon: SvgWidget(
//                             svg: controller.isCPassSecured.value
//                                 ? AssetSVG.hide
//                                 : AssetSVG.eye,
//                           ),
//                           labelText: LocaleKeys.confirmPassword,
//                           isRequired: true,
//                           validator: (v) => ValidatorUtil.comfirmPassword(
//                             v: v,
//                             passwordController: controller.passwordController,
//                             cPasswordController: controller.cPasswordController,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 30),
//                   _messengerButton(),
//                   const SizedBox(height: 30),
//                   PrimaryStringButton(
//                     text: LocaleKeys.save,
//                     onTap: () {
//                       if (controller.formKey.currentState!.validate()) {
//                         dismissKeyboard();
//                         controller.setUsernamePassword();
//                       }
//                     },
//                   ),
//                   const SizedBox(height: 15),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
// }

// _messengerButton() => Align(
//   alignment: Alignment.center,
//   child: Container(
//     width: 155,
//     padding: const EdgeInsets.symmetric(vertical: 8),
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(48),
//       color: AppColors.white,
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.blue.withValues(alpha: 0.2),
//           blurStyle: BlurStyle.outer,
//           blurRadius: 12,
//         ),
//       ],
//     ),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const SvgWidget(svg: AssetSVG.messenger),
//         const SizedBox(width: 5),
//         TextWidget(text: 'Messenger', color: AppColors.blue),
//       ],
//     ),
//   ),
// );

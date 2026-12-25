// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:travel_project/utils/asset/asset_svg.dart';
// import 'package:travel_project/utils/locale/locale_key.dart';
// import 'package:travel_project/widgets/bottom_sheet/default/base_default.dart';
// import 'package:travel_project/widgets/button/gradient_string_button.dart';
// import 'package:travel_project/widgets/input/custom_outlined_text_field.dart';
// import 'package:travel_project/widgets/others/svg_widget.dart';
// import 'package:travel_project/widgets/others/username_suggestion_widget.dart';
// import 'package:travel_project/widgets/text/text_widget.dart';

// class UsernameBottomSheet extends BaseDefaultBottomSheet {
//   @override
//   VoidCallback? get onShow => () {
//     Get.put(_ChangeUsernameCtl());
//   };

//   @override
//   VoidCallback? get onClose => () {
//     Get.delete<_ChangeUsernameCtl>();
//   };

//   @override
//   Widget? get child => Flexible(
//     child: Form(
//       // key: controller.formKey,
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: .start,
//           children: [
//             SizedBox(height: 15),
//             Padding(
//               padding: const .symmetric(horizontal: 8),
//               child: Column(
//                 spacing: 10,
//                 crossAxisAlignment: .start,
//                 children: const [
//                   TextWidget(
//                     text: 'Username',
//                     fontSize: 19,
//                     fontWeight: FontWeight.w600,
//                     maxLine: 3,
//                   ),
//                   TextWidget(
//                     text:
//                         'You\'ll me able to change your username back to KH93aa12 for another 14 days.',
//                     fontSize: 11,
//                     enableElipsis: false,
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 20),
//             CustomOutlinedTextField(
//               controller: TextEditingController(),
//               label: CustomOutlinedTextField.requiredLabel('Username'),
//               prefix: SvgWidget(svg: AssetSVG.person),
//               onChanged: (v) {
//                 // if (v.length >= 4 || v.isEmpty) {
//                 //   controller.debounceUsernameSuggestion();
//                 // }
//               },
//               validator: (v) {
//                 if (v == null || v.isEmpty) {
//                   return LocaleKeys().pleaseEnterUsername;
//                 }
//                 return null;
//               },
//             ),
//             UsernameSuggestionWidget(
//               listUserNameSuggestion: const ['abc', 'abc12', 'abc123'],
//               index: 0,
//               showListUsername: true,
//               // controller.listUserNameSuggestion.isNotEmpty,
//               onSelectedUsername: (i) {
//                 // controller.selectUsername(
//                 //   controller.listUserNameSuggestion[i],
//                 //   i,
//                 // );
//                 // controller.refreshUsernameSuggestion();
//               },
//             ),
//             // SizedBox(height: 30),
//             GradientStringButton(
//               text: LocaleKeys().save,
//               height: 52,
//               radius: 51,
//               onTap: () {
//                 // if (controller.formKey.currentState!.validate()) {
//                 //   dismissKeyboard();
//                 //   controller.setUsernamePassword();
//                 // }
//               },
//             ),
//             SizedBox(height: 15),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// class _ChangeUsernameCtl extends GetxController {}

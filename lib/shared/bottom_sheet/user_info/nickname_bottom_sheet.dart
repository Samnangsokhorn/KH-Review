// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:travel_project/utils/asset/asset_svg.dart';
// import 'package:travel_project/utils/locale/locale_key.dart';
// import 'package:travel_project/widgets/bottom_sheet/default/base_default.dart';
// import 'package:travel_project/widgets/button/gradient_string_button.dart';
// import 'package:travel_project/widgets/input/custom_outlined_text_field.dart';
// import 'package:travel_project/widgets/others/svg_widget.dart';
// import 'package:travel_project/widgets/text/text_widget.dart';

// class NicknameBottomSheet extends BaseDefaultBottomSheet {
//   @override
//   VoidCallback? get onShow => () {
//     Get.put(_ChangeNicknameCtl());
//   };

//   @override
//   VoidCallback? get onClose => () {
//     Get.delete<_ChangeNicknameCtl>();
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
//                     text: 'Nickname',
//                     fontSize: 19,
//                     fontWeight: FontWeight.w600,
//                     maxLine: 3,
//                   ),
//                   TextWidget(
//                     text:
//                         'ឈ្មោះបង្ហាញរបស់អ្នកនឹងត្រូវបានបង្ហាញនៅពេលអ្នកបង្ហោះការវាយតម្លៃ។ ឈ្មោះដែលបង្ហាញត្រូវតែមានតិចជាង 30 តួអក្សរ។',
//                     fontSize: 11,
//                     enableElipsis: false,
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 20),
//             CustomOutlinedTextField(
//               controller: TextEditingController(),
//               label: CustomOutlinedTextField.requiredLabel('Nickname'),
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

//             SizedBox(height: 30),
//             PrimaryStringButton(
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

// class _ChangeNicknameCtl extends GetxController {}

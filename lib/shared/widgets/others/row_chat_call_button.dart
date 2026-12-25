// import 'package:flutter/material.dart';
// import 'package:travel_project/utils/asset/asset_svg.dart';
// import 'package:travel_project/utils/theme/app_colors.dart';
// import 'package:travel_project/widgets/button/gradient_button.dart';
// import 'package:travel_project/widgets/button/one_color_button.dart';
// import 'package:travel_project/widgets/others/bottom_nav_bar_bg_widget.dart';
// import 'package:travel_project/widgets/others/svg_widget.dart';
// import 'package:travel_project/widgets/text/text_widget.dart';

// class RowChatCallButton extends StatelessWidget {
//   const RowChatCallButton({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BottomNavBarBGWidget(
//       child: Padding(
//         padding: const EdgeInsets.all(10),
//         child: Row(
//           children: [
//             Expanded(
//               child: OneColorButton(
//                 height: 50,
//                 bgColor: AppColors.red,
//                 onTap: () {},
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SvgWidget(svg: AssetSVG.chat1, color: AppColors.white),
//                     SizedBox(width: 10),
//                     TextWidget(text: 'Chat', color: AppColors.white),
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(width: 10),
//             Expanded(
//               child: GradientButton(
//                 height: 50,
//                 onTap: () {},
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SvgWidget(svg: AssetSVG.call1, color: AppColors.white),
//                     SizedBox(width: 10),
//                     TextWidget(text: 'Call', color: AppColors.white),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

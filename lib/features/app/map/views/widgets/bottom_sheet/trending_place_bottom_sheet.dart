// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:travel_project/core/routes/go_route.dart';
// import 'package:travel_project/core/asset/asset_svg.dart';
// import 'package:travel_project/core/theme/app_colors.dart';
// import 'package:travel_project/core/locale/locale_key.dart';
// import 'package:travel_project/shared/widgets/button/one_color_string_button.dart';
// import 'package:travel_project/shared/widgets/button/outlined_string_button.dart';
// import 'package:travel_project/shared/widgets/others/background_navigation_bar.dart';
// import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
// import 'package:travel_project/shared/widgets/others/toggle_check_widget.dart';
// import 'package:travel_project/shared/widgets/text/app_text.dart';

// showTrendingPlaceBottomSheet() {
//   Get.bottomSheet(
//     Material(
//       color: Get.theme.bottomSheetTheme.backgroundColor,
//       borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//       child: SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const SizedBox(height: 10),
//             const Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SizedBox(width: 22),
//                 AppText(text: LocaleKeys.trending, fontWeight: FontWeight.w600),
//                 IconButton(
//                   onPressed: routeBack,
//                   icon: SvgWidget(
//                     svg: AssetSVG.cancel,
//                     color: AppColors.black,
//                     width: 22,
//                     height: 22,
//                   ),
//                 ),
//               ],
//             ),
//             _trendingChild('ជម្រើសល្អ'),
//             _divider(),
//             _trendingChild('ចំណូលចិត្តក្នុងតំបន់'),
//             _divider(),
//             _trendingChild('ពេញនិយម'),
//             _divider(),
//             _trendingChild('ណែនាំ'),
//             const SizedBox(height: 8),
//             BackgroundNavigationBar(
//               child: Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedStringButton(
//                         onTap: () {},
//                         text: 'Reset',
//                         textColor: AppColors.whiteDarker,
//                         radius: 11,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     const Expanded(
//                       child: OneColorStringButton(
//                         text: 'Apply',
//                         bgColor: AppColors.blueDarker,
//                         height: 50,
//                         radius: 11,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// Widget _divider() => const Divider(height: 0, indent: 30, endIndent: 30);

// Widget _trendingChild(String label) => Container(
//   color: AppColors.transparent,
//   padding: const EdgeInsets.symmetric(horizontal: 30),
//   height: 50,
//   child: Row(
//     children: [
//       Expanded(
//         child: Row(
//           children: [
//             const Icon(Icons.trending_up),
//             const SizedBox(width: 8),
//             AppText(text: label),
//           ],
//         ),
//       ),
//       const ToggleCheckWidget(),
//     ],
//   ),
// );

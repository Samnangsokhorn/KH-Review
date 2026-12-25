// import 'package:flutter/material.dart';
// import 'package:travel_project/shared/widgets/card/main_card/custom_card.dart';
// import 'package:travel_project/core/theme/app_colors.dart';
// import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
// import 'package:travel_project/shared/widgets/text/app_text.dart';

// class AdCard extends StatelessWidget {
//   const AdCard({
//     super.key,
//     required this.index,
//     this.isInViewPort = false,
//     this.isImageAd = true,
//   });
//   final int index;
//   final bool isInViewPort;
//   final bool isImageAd;

//   @override
//   Widget build(BuildContext context) {
//     return CustomCard(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Stack(
//             children: [
//               if (isImageAd)
//                 ConstrainedBox(
//                   constraints: BoxConstraints(minHeight: 150),
//                   child: CustomCachedImage(
//                     width: double.infinity,
//                     radius: 15,
//                     image:
//                         'https://cdnb.artstation.com/p/assets/images/images/078/979/859/large/ibrahim-badsha-starbucks-out-story.jpg?1723620119',
//                   ),
//                 ),
//               // if (!isImageAd)
//               //   ConstrainedBox(
//               //     constraints: BoxConstraints(
//               //       minHeight: 150,
//               //       maxHeight: (AppSize.appWidth / 2) / (3 / 4),
//               //     ),
//               //     child: MomentVideoWidget(
//               //       url: testVideoUrls[index],
//               //       thumnail: testVideoUrls[index],
//               //       index: index,
//               //       play: isInViewPort,
//               //       // player: VideoService.instance.getPlayer(
//               //       //   id: testVideoUrls[index],
//               //       //   url: testVideoUrls[index],
//               //       // ),
//               //     ),
//               //   ),
//               Positioned(
//                 top: 8,
//                 right: 8,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 7,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.black.withValues(alpha: 0.3),
//                     borderRadius: BorderRadius.circular(35),
//                   ),
//                   child: AppText(
//                     text: 'Ad',
//                     color: AppColors.white,
//                     fontSize: 10,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//             child: Column(
//               children: const [
//                 AppText(
//                   text:
//                       'កាហ្វេ Outdoor ទាំង៥កន្លែងក្នុង ក្រុង សៀមរាប អាចអង្គុយលេងបានតាមមាត់ស្ទឹង',
//                   fontWeight: FontWeight.w600,
//                   enableResponsive: false,
//                   fontSize: 15,
//                   maxLine: 1,
//                 ),
//                 SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           CustomCachedImage(
//                             radius: 100,
//                             width: 17,
//                             height: 17,
//                             image:
//                                 'https://static.vecteezy.com/system/resources/previews/022/636/379/non_2x/starbucks-logo-starbucks-icon-transparent-free-png.png',
//                           ),
//                           SizedBox(width: 8),
//                           Expanded(
//                             child: AppText(
//                               text: 'Starbucks café',
//                               color: AppColors.whiteDarker,
//                               enableResponsive: false,
//                               maxLine: 1,
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Icon(Icons.arrow_outward, size: 15),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

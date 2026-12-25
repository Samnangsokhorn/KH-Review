import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route_name.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/others/row_location_widget.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class HorizontalListEvent extends StatelessWidget {
  const HorizontalListEvent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      scrollDirection: .horizontal,
      itemBuilder: (_, idx) {
        bool isFirstCard = idx == 0;
        bool isLastCard = idx == 5;
        return AppCard(
          margin: .fromLTRB(isFirstCard ? 5 : 0, 0, isLastCard ? 5 : 3, 10),
          width: 185,
          radius: 8,
          onTap: () {
            GoRoutes(routeName: RouteName.eventDetailScreen).toNamed();
          },
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Stack(
                alignment: .bottomStart,
                children: [
                  const CustomCachedImage(
                    radius: 8,
                    width: 185,
                    height: 126,
                    image:
                        'https://kh.checkpointspot.asia/assets/images/event/AEM26-Banner.jpg',
                  ),
                  Positioned(
                    left: 5,
                    bottom: 5,
                    child: Container(
                      padding: const .symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: isFirstCard
                            ? AppColors.blueDarker
                            : AppColors.green,
                        borderRadius: .circular(5),
                      ),
                      child: AppText(
                        text: isFirstCard ? 'នឹងមកដល់' : 'កំពុងបើក',
                        color: AppColors.white,
                        fontSize: 11,
                        enableResponsive: false,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const .symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    const Gap(7),
                    const AppText(
                      text:
                          'កម្ពុជាសូមស្វាគមន៍គណៈប្រតិភូទាំងអស់ដែលអញ្ជើញចូលរូមកម្ពុជាសូមស្វាគមន៍គណៈប្រតិភូទាំងអស់ដែលអញ្ជើញចូលរូម',
                      maxLine: 2,
                      enableResponsive: false,
                      fontWeight: .w500,
                    ),
                    const Gap(4),

                    const RowLocationWidget(locationText: 'ខ្លោងទ្វាទន្លេអ៊ុំ'),
                    const Gap(4),
                    Row(
                      children: [
                        SvgWidget(
                          svg: AssetSVG.calendar1,
                          color: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.color
                              ?.withValues(alpha: 0.45),
                          width: 15,
                          height: 15,
                        ),
                        const Gap(5),
                        Expanded(
                          child: AppText(
                            text: '2 Dec, 2026',
                            enableResponsive: false,
                            fontWeight: .w500,
                            fontSize: 12,
                            color: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.color
                                ?.withValues(alpha: 0.45),
                          ),
                        ),
                        AppText(
                          text: isFirstCard || idx == 3 ? 'Free' : 'Ticket',
                          enableResponsive: false,
                          fontWeight: .w500,
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      ],
                    ),
                    const Gap(5),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

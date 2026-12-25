import 'package:flutter/material.dart';
import 'package:fraction/fraction.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/utils/counter_util.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/core/routes/route.dart';
import 'package:travel_project/features/app_setting/view_models/app_setting_controller.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/widgets/card/app_card.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/enum_action.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class MomentCardInUserProfile extends StatelessWidget {
  const MomentCardInUserProfile({
    super.key,
    required this.momentModel,
    required this.index,
    this.radius = 6,
    this.onReceiveParsedMoment,
  });

  final MomentModel momentModel;
  final int index;
  final double radius;
  final void Function(MomentModel moment, EnumAction action)?
  onReceiveParsedMoment;

  bool get isPostAsVideo => momentModel.type?.toLowerCase() == 'videopost';

  bool get showMomentViewCountToOwner =>
      AppSettingController.instance.showMomentViewCountToOwner;

  bool get showMomentViewCountToViewer =>
      AppSettingController.instance.showMomentViewCountToViewer;

  bool get isMomentOwner =>
      momentModel.postedByUser?.sId == UserService.instance.myUserModel?.sId;

  bool get showViewCountDependOnAppSetting {
    if (isMomentOwner) return showMomentViewCountToOwner;
    return showMomentViewCountToViewer;
  }

  bool get isPinned => momentModel.isPinned ?? false;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const .only(bottom: 3),
      radius: radius,
      onTap: () async {
        final uniqueKey = TagUtil.generate();
        final result = isPostAsVideo
            ? await GoRoutes(
                routeName: RouteName.viewVideoMomentScreen,
                arguments: {
                  'tag': uniqueKey,
                  'isWithHero': false,
                  'showViewDetailBottomSheet': false,
                  'initialVideoController': null,
                  'momentModel': momentModel,
                },
              ).toNamed()
            : await GoRoutes(
                routeName: RouteName.viewPostMomentScreen,
                arguments: {
                  'tag': uniqueKey,
                  'initialPage': 0,
                  'isWithHero': false,
                  'momentModel': momentModel,
                },
              ).toNamed();
        if (result != null) {
          final moment = result['momentModel'] as MomentModel;
          final action = result['action'] as EnumAction;
          onReceiveParsedMoment?.call(moment, action);
        }
      },

      child: _postContentWidget(),
    );
  }

  Widget _postContentWidget() {
    Fraction fraction = Fraction.fromString(momentModel.aspectRatio ?? '3/4');
    return Stack(
      children: [
        if (isPostAsVideo)
          AspectRatio(
            aspectRatio: 3 / 4,
            child: CustomCachedImage(
              width: .infinity,
              radius: 6,
              image: checkNull(momentModel.cover?.thumbnail),
            ),
          ),
        if (!isPostAsVideo)
          AspectRatio(
            aspectRatio: fraction.toDouble(),
            child: CustomCachedImage(
              image: checkNull(momentModel.cover?.url),
              width: double.infinity,
              radius: radius,
            ),
          ),
        Positioned(
          top: 6,
          right: 6,
          left: 6,
          child: Row(
            children: [
              if (isPinned) const SvgWidget(svg: AssetSVG.pinWithBG),
              const Spacer(),
              if (isPostAsVideo) const SvgWidget(svg: AssetSVG.videoWithBG),
              if (!isPostAsVideo) ...[
                const SvgWidget(svg: AssetSVG.videoWithBG),
                const Gap(5),
                const SvgWidget(svg: AssetSVG.postWithBG),
              ],
            ],
          ),
        ),
        if (showViewCountDependOnAppSetting)
          Positioned(
            bottom: 8,
            left: 8,
            child: Row(
              children: [
                const SvgWidget(svg: AssetSVG.view),
                const SizedBox(width: 5),
                AppText(
                  text: CounterUtil.format(momentModel.viewCount ?? 0),
                  color: AppColors.white,
                  fontSize: 15,
                  enableResponsive: false,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

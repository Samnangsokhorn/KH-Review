import 'package:flutter/material.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/features/place/place_detail_route.dart';
import 'package:travel_project/features/user/user_profile_route.dart';
import 'package:travel_project/core/widgets/toast/app_toast.dart';
import 'package:travel_project/shared/widgets/text/expandable_detectable_text.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/utils/url_util.dart';

class MomentDescriptionText extends StatelessWidget {
  const MomentDescriptionText({
    super.key,
    required this.momentModel,
    this.padding,
    this.onToggleExpanded,
    this.isExpanded = false,
  });
  final MomentModel momentModel;
  final EdgeInsets? padding;
  final void Function(bool)? onToggleExpanded;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      padding: padding,
      child: ExpandableDetectableText(
        text: checkNull(momentModel.description),
        onToggleChanged: onToggleExpanded,
        isExpanded: isExpanded,
        mentions: momentModel.listMention,
        onMentionTap: (mentionText, type) {
          if (type == null) return;
          switch (type) {
            case .user:
              final mentionUser = momentModel.mentionedUsers
                  ?.where(
                    (e) => e.nickname == mentionText.replaceFirst('@', ''),
                  )
                  .firstOrNull;
              if (mentionUser != null) {
                UserProfileRoute.go(checkNull(mentionUser.sId));
              }
              break;
            case .place:
              final mentionPlace = momentModel.mentionedPlaces
                  ?.where(
                    (e) =>
                        e.nameEn == mentionText.replaceFirst('@', '') ||
                        e.nameKh == mentionText.replaceFirst('@', ''),
                  )
                  .firstOrNull;
              if (mentionPlace != null) {
                PlaceDetailRoute.go(mentionPlace);
              }
              break;
            case .hashtag:
              AppToast.show(mentionText);
              break;
            case .link:
              UrlUtil.launch(mentionText, mode: .external);
              break;
            case .phone:
              UrlUtil.launch(mentionText, mode: .phone);
              break;
            case .email:
              break;
          }
        },
      ),
    );
  }
}

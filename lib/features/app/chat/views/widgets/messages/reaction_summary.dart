import 'dart:math' as math;
import 'package:gap/gap.dart';
import 'package:travel_project/features/app/chat/models/temp/message_reaction.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/auth/auth.dart';
import 'package:travel_project/shared/widgets/image/squircle_profile_photo.dart';
import 'package:travel_project/core/utils/responsive_utils.dart';

typedef ReactionCapsuleWidth = double Function(List<MessageReaction> reactions);

class ReactionSummary extends StatelessWidget {
  const ReactionSummary({
    super.key,
    required this.reactions,
    required this.isMine,
    required this.reactionCapsuleInnerWidth,
    this.currentUserId = MockChatData.currentUserId,
    this.inline = false,
    this.heartAnimation,
  });

  static const int _maximumVisibleEmojiCount = 3;
  static const int _maximumVisibleProfileCount = 3;
  static const double _profileSize = 18;
  static const double _profileOverlap = 5;

  final List<MessageReaction> reactions;
  final bool isMine;
  final ReactionCapsuleWidth reactionCapsuleInnerWidth;
  final String currentUserId;
  final bool inline;
  final Animation<double>? heartAnimation;

  @override
  Widget build(BuildContext context) {
    Widget animateHeart(String emoji, Widget child) {
      final animation = heartAnimation;
      if (emoji != '❤️' || animation == null) return child;
      return AnimatedBuilder(
        key: const ValueKey('double-tap-heart-animation'),
        animation: animation,
        child: child,
        builder: (context, child) {
          final arc = math.sin(animation.value * math.pi);
          return Transform.translate(
            offset: Offset(0, -8 * arc),
            child: Transform.scale(scale: 1 + 0.16 * arc, child: child),
          );
        },
      );
    }

    final counts = <String, int>{};
    for (final reaction in reactions) {
      counts.update(reaction.emoji, (count) => count + 1, ifAbsent: () => 1);
    }

    final sortedReactions = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final visibleReactions = sortedReactions.take(_maximumVisibleEmojiCount);
    final visibleProfiles = <MessageReaction>[];
    final visibleUserIds = <String>{};
    for (final reaction in reactions.reversed) {
      if (!visibleUserIds.add(reaction.userId)) continue;
      visibleProfiles.add(reaction);
      if (visibleProfiles.length == _maximumVisibleProfileCount) break;
    }
    final capsuleWidth = reactionCapsuleInnerWidth(reactions);

    Color backgroundColor() {
      if (inline) {
        return Theme.of(
              context,
            ).textTheme.displayMedium?.color?.withValues(alpha: 0.2) ??
            AppColors.black.withValues(alpha: 0.2);
      }
      return isMine ? Theme.of(context).primaryColor : AppColors.whiteF2;
    }

    Offset offset() {
      if (ResponsiveUtils.isSmallPhone || ResponsiveUtils.isNormalPhone) {
        return const Offset(0.3, 1.3);
      } else {
        return const Offset(1.5, 1.5);
      }
    }

    final capsuleColor = backgroundColor();

    return Transform.translate(
      offset: inline ? Offset.zero : const Offset(0, -10),
      child: Container(
        margin: inline
            ? EdgeInsets.zero
            : EdgeInsets.only(left: isMine ? 68 : 12, right: isMine ? 8 : 56),
        // padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
        child: Container(
          width: capsuleWidth,
          // height: 26,
          // padding: const EdgeInsets.symmetric(horizontal: 8),
          padding: const .symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: capsuleColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...visibleReactions.map(
                  (entry) => Padding(
                    padding: const .symmetric(horizontal: 1),
                    child: Transform.translate(
                      offset: offset(),
                      child: animateHeart(
                        entry.key,
                        Text(
                          entry.key,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: ResponsiveUtils.value(
                              small: 13,
                              normal: 13,
                              large: 16,
                            ),
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // if (reactions.length > 1) ...[
                //   const Gap(4),
                //   Text(
                //     reactions.length.toString(),
                //     style: TextStyle(
                //       color: isMine ? AppColors.white : AppColors.black,
                //       fontSize: 13,
                //       fontWeight: FontWeight.w600,
                //       height: 1,
                //     ),
                //   ),
                // ],
                if (visibleProfiles.isNotEmpty) ...[
                  const Gap(4),
                  SizedBox(
                    width:
                        _profileSize +
                        ((visibleProfiles.length - 1) *
                            (_profileSize - _profileOverlap)),
                    height: _profileSize,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (
                          var index = 0;
                          index < visibleProfiles.length;
                          index++
                        )
                          Positioned(
                            left: index * (_profileSize - _profileOverlap),
                            child: SquircleProfilePhoto(
                              userModel: _profileFor(visibleProfiles[index]),
                              width: _profileSize,
                              height: _profileSize,
                              fontSizeNoImage: 9,
                              fontWeight: FontWeight.w600,
                              borderWidth: 1,
                              borderColor: capsuleColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  UserModel _profileFor(MessageReaction reaction) {
    final cachedUser = reaction.userId == currentUserId
        ? UserService.instance.myUserModel
        : UserService.instance.getUser(reaction.userId);
    if (cachedUser?.sId?.isNotEmpty == true ||
        cachedUser?.profilePicture?.isNotEmpty == true ||
        cachedUser?.userName?.isNotEmpty == true) {
      return cachedUser!;
    }

    final chatUser = reaction.user;
    return UserModel(
      sId: reaction.userId,
      userName: chatUser?.name ?? reaction.userId,
      profilePicture: chatUser?.avatarUrl,
    );
  }
}

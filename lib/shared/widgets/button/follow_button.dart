import 'package:flutter/material.dart';
import 'package:travel_project/core/network/server_response.dart';
import 'package:travel_project/features/user/models/relationship_model.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/user/view_models/repository/user_repository.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/bottom_sheet/unfollow_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class FollowButton extends StatefulWidget {
  const FollowButton({
    super.key,
    required this.userModel,
    required this.onToggleFollowStatus,
    this.isFollower = false,
    this.isMyFollow = false,
  });

  final UserModel userModel;
  final void Function(bool isFollowing)? onToggleFollowStatus;
  final bool isFollower;
  final bool isMyFollow;

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  RelationshipModel? get relationshipModel =>
      widget.userModel.relationshipModel;

  bool get isFollowingBack => relationshipModel?.isFollowingBack ?? false;

  bool get isMe =>
      widget.userModel.sId == UserService.instance.myUserModel?.sId;

  final _userRepository = UserRepository();

  bool isFollowing = false;

  bool _showFollowButton = true;

  @override
  void initState() {
    isFollowing = relationshipModel?.isFollowing ?? false;
    _showFollowButton = relationshipModel?.isFollowing == false;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant FollowButton oldWidget) {
    if (oldWidget.userModel.relationshipModel?.isFollowing !=
        relationshipModel?.isFollowing) {
      isFollowing = relationshipModel?.isFollowing ?? false;
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    if (isMe || !_showFollowButton) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () async {
        if (isFollowing) {
          final shouldUnFollow = await UnfollowBottomSheet(
            userModel: widget.userModel,
          ).show();

          if (shouldUnFollow != null) {
            if (isFollowing) {
              setState(() {
                isFollowing = false;
              });
              widget.onToggleFollowStatus?.call(false);
            }
            unFollow(widget.userModel);
          }
        } else {
          if (!isFollowing) {
            setState(() {
              isFollowing = true;
            });
            widget.onToggleFollowStatus?.call(true);
          }

          follow(widget.userModel);
        }
      },
      child: Container(
        padding: .symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: .circular(defaultRadius),
          border: .all(width: 0.6, color: color),
        ),
        child: AppText(
          text: label,
          color: color,
          fontSize: 14,
          enableElipsis: false,
          enableResponsive: false,
        ),
      ),
    );
  }

  Color get color {
    if (isFollowing) {
      return Theme.of(
            context,
          ).textTheme.displayMedium?.color?.withValues(alpha: 0.5) ??
          AppColors.black.withValues(alpha: 0.7);
    } else {
      return AppColors.primary;
    }
  }

  String get label {
    if (isFollowing || isFollowing && isFollowingBack) {
      return LocaleKeys.followed;
    } else if (!isFollowingBack && !isFollowing) {
      return LocaleKeys.follow;
    } else if (isFollowingBack && !isFollowing) {
      return LocaleKeys.followback;
    }
    return '';
  }

  Future<void> follow(UserModel userModel) async {
    try {
      final res = await _userRepository.follow(checkNull(userModel.sId));

      res.handle(
        onSuccess: (data) {
          widget.onToggleFollowStatus?.call(true);
          // Future.delayed(Duration(seconds: 1), () {
          //   AppToast.show('You followed ${checkNull(userModel.nickname)}.');
          // });
        },
        onFailed: (statusCode, data) {
          if (statusCode == 409) {
            widget.onToggleFollowStatus?.call(true);
          } else {
            widget.onToggleFollowStatus?.call(false);
          }
        },
      );
    } catch (_) {
      widget.onToggleFollowStatus?.call(false);
    }
  }

  Future<void> unFollow(UserModel userModel) async {
    try {
      final res = await _userRepository.unFollow(checkNull(userModel.sId));
      res.handle(
        onSuccess: (data) {
          widget.onToggleFollowStatus?.call(false);
          // Future.delayed(Duration(seconds: 1), () {
          //   AppToast.show('You unfollowed ${checkNull(userModel.nickname)}');
          // });
        },
        onFailed: (statusCode, data) {
          if (statusCode == 404) {
            widget.onToggleFollowStatus?.call(false);
          } else {
            widget.onToggleFollowStatus?.call(true);
          }
        },
      );
    } catch (_) {
      widget.onToggleFollowStatus?.call(true);
    }
  }
}

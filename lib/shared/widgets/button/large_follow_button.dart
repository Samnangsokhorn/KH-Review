import 'package:flutter/material.dart';
import 'package:travel_project/core/network/server_response.dart';
import 'package:travel_project/core/widgets/botton/app_gradient_button.dart';
import 'package:travel_project/features/user/models/relationship_model.dart';
import 'package:travel_project/features/user/models/user_model.dart';
import 'package:travel_project/features/user/view_models/repository/user_repository.dart';
import 'package:travel_project/services/user_service.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/theme/gradient_colors.dart';
import 'package:travel_project/shared/bottom_sheet/unfollow_bottom_sheet.dart';

class LargeFollowButton extends StatefulWidget {
  const LargeFollowButton({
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
  State<LargeFollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<LargeFollowButton> {
  RelationshipModel? get relationshipModel =>
      widget.userModel.relationshipModel;

  bool get isFollowingBack => relationshipModel?.isFollowingBack ?? false;

  bool get isMutual => relationshipModel?.isMutual ?? false;

  bool get isMe =>
      widget.userModel.sId == UserService.instance.myUserModel?.sId;

  final _userRepository = UserRepository();

  bool isFollowing = false;

  @override
  void initState() {
    isFollowing = relationshipModel?.isFollowing ?? false;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant LargeFollowButton oldWidget) {
    if (oldWidget.userModel.relationshipModel?.isFollowing !=
        relationshipModel?.isFollowing) {
      isFollowing = relationshipModel?.isFollowing ?? false;
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    if (isMe) return const SizedBox.shrink();
    return AppGradientButton(
      text: label,
      textColor: labelColor,
      backgroundColor: bgColor,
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
    );
  }

  LinearGradient get bgColor {
    if (isFollowing) {
      return LinearGradient(
        colors: [
          HexColor.fromHex('#0070FF').withValues(alpha: 0.04),
          HexColor.fromHex('#0070FF').withValues(alpha: 0.04),
        ],
      );
    } else {
      return GradientColors.blue();
    }
  }

  Color get labelColor {
    if (isFollowing) {
      return AppColors.black;
    } else {
      return AppColors.white;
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
          // Map<String, dynamic>? user = data['data']['user'];
          // if (user != null) {
          //   final u = UserModel.fromMap(user);
          //   UserService.instance.setUser(u);
          // }
          // Future.delayed(Duration(seconds: 1), () {
          //   AppToast.show('You followed ${checkNull(userModel.nickname)}.');
          // });
        },
        onFailed: (statusCode, data) {
          widget.onToggleFollowStatus?.call(false);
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
          // Map<String, dynamic>? user = data['data']['user'];
          // if (user != null) {
          //   final u = UserModel.fromMap(user);
          //   UserService.instance.setUser(u);
          // }
          // Future.delayed(Duration(seconds: 1), () {
          //   AppToast.show('You unfollowed ${checkNull(userModel.nickname)}');
          // });
        },
        onFailed: (statusCode, data) {
          widget.onToggleFollowStatus?.call(true);
        },
      );
    } catch (_) {
      widget.onToggleFollowStatus?.call(true);
    }
  }
}

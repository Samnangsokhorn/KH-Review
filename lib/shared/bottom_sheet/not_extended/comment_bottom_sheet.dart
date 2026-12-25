import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/interactions/comment/comment_text_field.dart';
import 'package:travel_project/features/interactions/comment/comment_text_field_focused.dart';
import 'package:travel_project/features/interactions/comment/list_comment.dart';
import 'package:travel_project/features/interactions/comment/view_models/comment_controller.dart';
import 'package:travel_project/features/moment/models/moment_model.dart';
import 'package:travel_project/core/routes/go_route.dart';
import 'package:travel_project/shared/dialog/ban_dialog.dart';
import 'package:travel_project/shared/widgets/others/background_navigation_bar.dart';
import 'package:travel_project/shared/widgets/others/bottom_sheet_indicator.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/utils/tag_util.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class CommentBottomSheet {
  static void show({required MomentModel momentModel}) {
    Get.bottomSheet(
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: bottomSheetRadius),
      enterBottomSheetDuration: const Duration(milliseconds: 200),
      exitBottomSheetDuration: const Duration(milliseconds: 200),
      _CommentChildWidget(momentModel: momentModel),
    );
  }
}

class _CommentChildWidget extends StatefulWidget {
  const _CommentChildWidget({required this.momentModel});
  final MomentModel momentModel;

  @override
  State<_CommentChildWidget> createState() => __CommentChildWidgetState();
}

class __CommentChildWidgetState extends State<_CommentChildWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  final Duration defaultAnimationDuration = const Duration(milliseconds: 300);

  late String tag;
  late CommentController commentCtl;

  MomentModel get momentModel => widget.momentModel;
  String get momentID => checkNull(momentModel.momentID);

  @override
  void initState() {
    tag = TagUtil.generate();
    animationController = AnimationController(
      vsync: this,
      duration: defaultAnimationDuration,
    );
    commentCtl = Get.put<CommentController>(
      CommentController(momentID),
      tag: tag,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: routeBack,
      child: Material(
        elevation: 0,
        color: AppColors.transparent,
        child: Stack(
          alignment: .bottomCenter,
          children: [
            GestureDetector(
              onTap: () => commentCtl.focusNode.unfocus(),
              child: SafeArea(
                bottom: false,
                child: DraggableScrollableSheet(
                  expand: true,
                  snap: true,
                  initialChildSize: 0.6,
                  minChildSize: 0.25,
                  maxChildSize: 0.85,
                  snapSizes: const [0.45, 0.85],
                  builder: (context, scrollController) => Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).bottomSheetTheme.backgroundColor,
                      borderRadius: bottomSheetRadius,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BottomSheetIndicator(),
                        const SizedBox(height: 5),
                        Expanded(
                          child: ListComment(
                            tag: tag,
                            momentModel: momentModel,
                            scrollController: scrollController,
                            topSliverWidget: SliverAppBar(
                              leading: const SizedBox.shrink(),
                              primary: false,
                              pinned: true,
                              elevation: 0,
                              toolbarHeight: 35,
                              title: AppText(
                                text:
                                    '${momentModel.interactionModel?.commentCount ?? 0} ${LocaleKeys.comments.tr}',
                                fontSize: 15,
                                fontWeight: .w500,
                              ),
                            ),
                          ),
                        ),
                        BackgroundNavigationBar(
                          child: CommentTextField(
                            controller: commentCtl.commetTextCtl,
                            onTap: () {
                              if (commentCtl.isRestricted) {
                                BanDialog(
                                  title: LocaleKeys.titleRestictComment,
                                  description: LocaleKeys.descRestictComment,
                                  alignment: .bottomCenter,
                                  barrierColor: AppColors.transparent,
                                ).show();
                                return;
                              }
                              commentCtl.mode = .normal;
                              commentCtl.focusNode.requestFocus();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            GetBuilder<CommentController>(
              tag: tag,
              builder: (cCtl) {
                if (commentCtl.isFocused) {
                  return Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                        cCtl.mode = .normal;
                        cCtl.focusNode.unfocus();
                      },
                      child: Container(color: Colors.black26),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            GetBuilder<CommentController>(
              tag: tag,
              builder: (cCtl) {
                return IgnorePointer(
                  ignoring: !cCtl.isFocused,
                  child: Opacity(
                    opacity: cCtl.isFocused ? 1 : 0,
                    child: CommentTextFieldFocused(
                      commentController: cCtl,
                      momentModel: momentModel,
                      enabled: true,
                      animationController: animationController,
                      mode: cCtl.mode,
                      onSend: (text, image) {
                        cCtl.createCommentOrReply(text: text, image: image);
                      },
                      onEdit: (text) => cCtl.editComment(text: text),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

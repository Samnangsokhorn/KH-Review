// import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:travel_project/features/app/chat/models/temp/reply_message.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_message_preview_text.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ReplyComposition extends StatelessWidget {
  const ReplyComposition({
    super.key,
    required this.reply,
    required this.replierName,
    required this.isMine,
    required this.messageBubble,
    this.currentUserId = MockChatData.currentUserId,
    this.onTap,
  });

  final ReplyMessage reply;
  final String replierName;
  final bool isMine;
  final Widget messageBubble;
  final String currentUserId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final preview = chatMessagePreviewText(
      content: reply.content,
      location: reply.location,
      attachments: reply.attachments,
      fallback: LocaleKeys.message.tr,
      locationLabel: LocaleKeys.location.tr,
    );
    final textTheme = Theme.of(context).textTheme;
    final mutedTextColor =
        textTheme.displayMedium?.color?.withValues(alpha: 0.4) ??
        AppColors.grey.withValues(alpha: 0.4);

    final targetName = reply.sender?.id == currentUserId
        ? 'You'
        : reply.sender?.name ?? 'User';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isMine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Semantics(
          button: onTap != null,
          label: LocaleKeys.replyToMessage.tr,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 18, right: 18, bottom: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgWidget(svg: AssetSVG.replyChat),
                  const SizedBox(width: 8),
                  Flexible(
                    child: AppText(
                      text:
                          '$replierName ${LocaleKeys.repliedTo.tr} $targetName',
                      color: mutedTextColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: isMine ? 18 : 0,
              right: isMine ? 0 : 18,
              height: 54,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: ChatBlurryBackground(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  blurSigma: 12,
                  tint: AppColors.white.withValues(alpha: 0.25),
                  reduceOnLowEndDevices: true,
                  reducedTint: AppColors.white.withValues(alpha: 0.35),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            textTheme.displayMedium?.color ??
                            AppColors.primaryDark,
                        fontSize: 14,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 36),
              child: messageBubble,
            ),
          ],
        ),

        // New layout: the message width is constrained to a max width, and the
        // LayoutBuilder(
        //   builder: (context, constraints) {
        //     final maxWidth = math.min(
        //       constraints.maxWidth,
        //       MediaQuery.sizeOf(context).width * 0.75,
        //     );
        //     final previewStyle = DefaultTextStyle.of(context).style.copyWith(
        //       color: AppColors.primaryDark,
        //       fontSize: 14,
        //       height: 1,
        //     );
        //     final painter = TextPainter(
        //       text: TextSpan(text: preview, style: previewStyle),
        //       textDirection: Directionality.of(context),
        //       textScaler: MediaQuery.textScalerOf(context),
        //       locale: Localizations.maybeLocaleOf(context),
        //       maxLines: 1,
        //     )..layout(maxWidth: math.max(0, maxWidth - 50));
        //     // Include the preview's 32px padding and 18px staggered inset.
        //     final minWidth = math.min(maxWidth, painter.width + 50);
        //     painter.dispose();

        //     return ConstrainedBox(
        //       constraints: BoxConstraints(
        //         minWidth: minWidth,
        //         maxWidth: maxWidth,
        //       ),
        //       child: Stack(
        //         clipBehavior: Clip.none,
        //         children: [
        //           Positioned(
        //             top: 0,
        //             left: isMine ? 18 : 0,
        //             right: isMine ? 0 : 18,
        //             height: 54,
        //             child: GestureDetector(
        //               behavior: HitTestBehavior.opaque,
        //               onTap: onTap,
        //               child: ChatBlurryBackground(
        //                 borderRadius: const BorderRadius.only(
        //                   topLeft: Radius.circular(18),
        //                   topRight: Radius.circular(18),
        //                   bottomLeft: Radius.circular(8),
        //                   bottomRight: Radius.circular(8),
        //                 ),
        //                 blurSigma: 12,
        //                 tint: AppColors.white.withValues(alpha: 0.25),
        //                 padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
        //                 child: Align(
        //                   alignment: Alignment.topLeft,
        //                   child: Text(
        //                     preview,
        //                     maxLines: 1,
        //                     overflow: TextOverflow.ellipsis,
        //                     style: previewStyle,
        //                   ),
        //                 ),
        //               ),
        //             ),
        //           ),
        //           Padding(
        //             padding: const EdgeInsets.only(top: 36),
        //             child: ConstrainedBox(
        //               constraints: BoxConstraints(minWidth: minWidth),
        //               child: messageBubble,
        //             ),
        //           ),
        //         ],
        //       ),
        //     );
        //   },
        // ),
      ],
    );
  }
}

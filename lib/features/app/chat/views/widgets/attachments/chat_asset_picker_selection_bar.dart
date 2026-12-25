import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/chat_asset_picker_result.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/attachments/chat_attachment_type_button.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/utils/enum/chat_attachment_type.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatAssetPickerSelectionBar extends GetView<ChatAssetPickerController> {
  const ChatAssetPickerSelectionBar({super.key, this.onAssetsSelected});

  final ValueChanged<ChatAssetPickerResult>? onAssetsSelected;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.selectedCount;

      return ChatBlurryBackground(
        blurSigma: 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.fromLTRB(
            12,
            8,
            12,
            MediaQuery.paddingOf(context).bottom.clamp(12, 24).toDouble(),
          ),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).cardColor.withValues(alpha: count > 0 ? 1 : 0.9),
            border: Border(
              top: BorderSide(
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: count > 0
                ? _SelectedAssetsActions(
                    onAssetsSelected: onAssetsSelected,
                    count: count,
                  )
                : const _EmptySelectionActions(),
          ),
        ),
      );
    });
  }
}

class _SelectedAssetsActions extends GetView<ChatAssetPickerController> {
  const _SelectedAssetsActions({this.onAssetsSelected, required this.count});

  final ValueChanged<ChatAssetPickerResult>? onAssetsSelected;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 64,
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.captionController,
                  focusNode: controller.captionFocusNode,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 1,
                  onTap: () =>
                      controller.isCaptionEmojiPickerVisible.value = false,
                  decoration: InputDecoration(
                    hintText: '${LocaleKeys.addCaption.tr}...',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 8,
                    ),
                    prefixIcon: IconButton(
                      tooltip: 'Add emoji',
                      onPressed: controller.toggleCaptionEmojiPicker,
                      icon: Obx(
                        () => Icon(
                          controller.isCaptionEmojiPickerVisible.value
                              ? Icons.keyboard_rounded
                              : Icons.sentiment_satisfied_alt_outlined,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          size: 28,
                        ),
                      ),
                    ),

                    suffixIcon: Padding(
                      padding: const .all(6),
                      child: Material(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(24),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            final result = controller.takeSelectionResult();
                            if (onAssetsSelected case final callback?) {
                              callback(result);
                            } else {
                              Navigator.of(context).pop(result);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppText(
                                  text: '$count',
                                  color: AppColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  enableResponsive: false,
                                ),
                                const SizedBox(width: 10),
                                SvgWidget(
                                  svg: AssetSVG.chatSend,
                                  color: AppColors.white,
                                  width: 16,
                                  height: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Obx(
          () => controller.isCaptionEmojiPickerVisible.value
              ? SizedBox(
                  height: 260,
                  child: EmojiPicker(
                    textEditingController: controller.captionController,
                    config: Config(
                      height: null,
                      locale: Localizations.localeOf(context),
                      checkPlatformCompatibility: true,
                      categoryViewConfig: const CategoryViewConfig(
                        categoryIcons: CategoryIcons(),
                      ),
                      bottomActionBarConfig: const BottomActionBarConfig(
                        enabled: false,
                      ),
                      emojiViewConfig: const EmojiViewConfig(
                        columns: 7,
                        emojiSizeMax: 28,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _EmptySelectionActions extends StatelessWidget {
  const _EmptySelectionActions();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 32,
        children: [
          ChatAttachmentTypeButton(
            type: ChatAttachmentType.media,
            svgPath: AssetSVG.chatGallery,
          ),
          ChatAttachmentTypeButton(
            type: ChatAttachmentType.file,
            svgPath: AssetSVG.chatClipFile,
          ),
        ],
      ),
    );
  }
}

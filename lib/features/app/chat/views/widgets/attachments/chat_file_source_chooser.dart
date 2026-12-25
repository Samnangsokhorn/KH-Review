import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatFileSourceChooser extends GetView<ChatAssetPickerController> {
  const ChatFileSourceChooser({super.key, required this.scrollController});

  final ScrollController scrollController;

  Future<void> _pick(BuildContext context, FileType type) async {
    final files = await controller.pickFiles(type);
    if (files.isNotEmpty && context.mounted) {
      await ChatController.find.addLocalFileMessage(files);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          sliver: SliverList.list(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: .circular(16),
                ),
                child: Column(
                  children: [
                    _FileSourceButton(
                      icon: AssetSVG.chatOutlineGallery,
                      title: LocaleKeys.selectFromGallery.tr,
                      onTap: () => _pick(context, FileType.media),
                    ),
                    Divider(
                      height: 0,
                      thickness: 0.5,
                      indent: 47,
                      color: AppColors.grey.withValues(alpha: 0.3),
                    ),
                    _FileSourceButton(
                      icon: AssetSVG.chatCloudOutline,
                      title: LocaleKeys.selectFromFile.tr,
                      onTap: () => _pick(context, FileType.any),
                    ),
                  ],
                ),
              ),
              Obx(() {
                final files = ChatController.find.recentFileAttachments;
                if (files.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(24),
                    AppText(
                      text: LocaleKeys.recentlySendFiles,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(
                        context,
                      ).textTheme.displayMedium?.color?.withValues(alpha: 0.3),
                    ),
                    const Gap(8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: .circular(16),
                      ),
                      child: Column(
                        children: [
                          ...files.map(
                            (file) => _RecentFileTile(
                              attachment: file,
                              onTap: () {
                                ChatController.find.resendFileAttachment(file);
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentFileTile extends StatelessWidget {
  const _RecentFileTile({required this.attachment, required this.onTap});

  final MessageAttachment attachment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
          child: Row(
            children: [
              SvgWidget(
                svg: AssetSVG.chatFile,
                color: AppColors.primary,
                width: 34,
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: attachment.originalName.isEmpty
                          ? LocaleKeys.document
                          : attachment.originalName,
                      maxLine: 1,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    if (attachment.formattedSize.isNotEmpty) ...[
                      const Gap(4),
                      AppText(
                        text: attachment.formattedSize,
                        maxLine: 1,
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).textTheme.displayMedium?.color
                            ?.withValues(alpha: 0.5),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileSourceButton extends StatelessWidget {
  const _FileSourceButton({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final String icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return Material(
      color: cardColor.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              SvgWidget(
                svg: icon,
                color: AppColors.primary,
                width: 28,
                height: 28,
              ),
              // Icon(icon, color: AppColors.primary, size: 25),
              const Gap(13),
              AppText(text: title, fontSize: 11, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

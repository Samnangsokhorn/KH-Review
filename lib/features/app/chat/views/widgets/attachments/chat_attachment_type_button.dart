import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/view_models/chat_asset_picker_controller.dart';
import 'package:travel_project/features/app/home/home.dart';
import 'package:travel_project/core/utils/enum/chat_attachment_type.dart';

class ChatAttachmentTypeButton extends StatelessWidget {
  const ChatAttachmentTypeButton({
    super.key,
    required this.type,
    required this.svgPath,
  });

  final ChatAttachmentType type;
  final String svgPath;

  @override
  Widget build(BuildContext context) {
    return GetX<ChatAssetPickerController>(
      builder: (controller) {
        final isSelected = controller.attachmentType.value == type;

        return GestureDetector(
          onTap: () => controller.changeAttachmentType(type),
          behavior: .translucent,
          child: Column(
            children: [
              SizedBox(
                width: 126,
                child: SvgWidget(
                  svg: svgPath,
                  width: 24,
                  height: 24,
                  color: isSelected
                      ? AppColors.primary
                      : Theme.of(context).textTheme.displayMedium?.color,
                ),
              ),

              const Gap(4),

              AppText(
                text: title,
                fontSize: 12,
                color: isSelected
                    ? AppColors.primary
                    : Theme.of(context).textTheme.displayMedium?.color,
              ),
            ],
          ),
        );
      },
    );
  }

  String get title {
    switch (type) {
      case ChatAttachmentType.media:
        return LocaleKeys.gallery.tr;
      case ChatAttachmentType.file:
        return LocaleKeys.file.tr;
    }
  }
}

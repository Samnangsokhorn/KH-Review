import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatDeleteMessageResult {
  const ChatDeleteMessageResult({required this.deleteForEveryone});

  final bool deleteForEveryone;
}

Future<ChatDeleteMessageResult?> showChatDeleteMessageDialog(
  BuildContext context, {
  required String recipientName,
  bool allowDeleteForEveryone = true,
}) {
  return showDialog<ChatDeleteMessageResult>(
    context: context,
    builder: (_) => ChatDeleteMessageDialog(
      recipientName: recipientName,
      allowDeleteForEveryone: allowDeleteForEveryone,
    ),
  );
}

class ChatDeleteMessageDialog extends StatefulWidget {
  const ChatDeleteMessageDialog({
    super.key,
    required this.recipientName,
    this.title = 'Do you want to delete this message?',
    this.allowDeleteForEveryone = true,
  });

  final String recipientName;
  final String title;
  final bool allowDeleteForEveryone;

  @override
  State<ChatDeleteMessageDialog> createState() =>
      _ChatDeleteMessageDialogState();
}

class _ChatDeleteMessageDialogState extends State<ChatDeleteMessageDialog> {
  bool _deleteForEveryone = false;

  void _toggleDeleteForEveryone() {
    setState(() => _deleteForEveryone = !_deleteForEveryone);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const .all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              text: widget.title,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              enableElipsis: false,
            ),
            if (widget.allowDeleteForEveryone) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _toggleDeleteForEveryone,
                // borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: .start,
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Transform.scale(
                          scale: 1.3,
                          child: Checkbox(
                            value: _deleteForEveryone,
                            activeColor: Theme.of(context).primaryColor,
                            side: BorderSide(
                              color:
                                  Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.color
                                      ?.withValues(alpha: 0.32) ??
                                  Colors.black.withValues(alpha: 0.32),
                              width: 0.8,
                            ),
                            onChanged: (_) => _toggleDeleteForEveryone(),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const Gap(4),
                      Expanded(
                        child: AppText(
                          text:
                              '${LocaleKeys.alsoDeleteFor.tr} ${widget.recipientName}',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          maxLine: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: AppText(text: LocaleKeys.cancel, fontSize: 13),
                ),
                const Gap(26),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(
                    ChatDeleteMessageResult(
                      deleteForEveryone: _deleteForEveryone,
                    ),
                  ),
                  child: AppText(
                    text: LocaleKeys.delete,
                    color: AppColors.red,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:travel_project/core/widgets/botton/app_button.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class ChatPickerAccessState extends StatelessWidget {
  const ChatPickerAccessState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.09),
              ),
              child: Icon(icon, size: 34, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            AppText(
              text: title,
              textAlign: TextAlign.center,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              enableResponsive: false,
            ),
            const SizedBox(height: 6),
            AppText(
              text: description,
              textAlign: TextAlign.center,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              enableResponsive: false,
              enableElipsis: false,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 180,
              child: AppButton(
                text: actionLabel,
                height: 44,
                radius: 100,
                onTap: onAction,
              ),
            ),
            if (secondaryLabel != null && onSecondaryAction != null)
              TextButton(
                onPressed: onSecondaryAction,
                child: AppText(
                  text: secondaryLabel!,
                  color: AppColors.primary,
                  enableResponsive: false,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ScrollableChatPickerAccessState extends StatelessWidget {
  const ScrollableChatPickerAccessState({
    super.key,
    required this.scrollController,
    required this.child,
  });

  final ScrollController scrollController;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
    );
  }
}
